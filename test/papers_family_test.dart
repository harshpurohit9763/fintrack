// Papers, the backup reminder, the Excel file and sharing with the family.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/prefs.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/family_share.dart';
import 'package:fintrack/services/reminder_plan.dart';
import 'package:fintrack/services/report_service.dart';
import 'package:fintrack/services/sheet_files.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = dateOf(2026, 12, 15);
  late AppDatabase db;
  late Repository repo;
  late FinanceStore store;
  Future<void> settle() => Future.delayed(const Duration(milliseconds: 80));
  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
    store = FinanceStore(repo, clock: () => now)..onInit();
    await settle();
  });
  tearDown(() async {
    store.onClose();
    await db.close();
  });
  int cat(String icon) => store.categories.firstWhere((c) => c.icon == icon).id;
  Future<void> entry(EntryKind k, int rupees, String icon, {String note = ''}) =>
      repo.saveEntry(EntriesCompanion.insert(
          kind: k, amount: rupees * 100, categoryId: cat(icon), date: now, note: note));
  Future<int> loan([String name = 'Home', String lender = 'HDFC Bank']) =>
      repo.saveLoan(LoansCompanion.insert(
          name: name,
          lender: lender,
          category: LoanCategory.home,
          method: InterestMethod.reducing,
          rest: InterestRest.monthly,
          principal: 500000000,
          rate: 8.5,
          startDate: dateOf(2026, 11, 20),
          firstEmi: dateOf(2026, 12, 20),
          tenure: 240,
          reminderDays: ''));
  final a = Uint8List.fromList([1, 2, 3, 0, 255]), b = Uint8List.fromList([9, 8]);
  Future<void> paper({DateTime? until}) => repo.savePaper(
      PapersCompanion.insert(
          name: 'Fridge bill',
          kind: PaperKind.warranty,
          expiresOn: Value(until),
          reminderDays: const Value('7,0'),
          note: ''),
      add: [(pdf: false, bytes: a), (pdf: true, bytes: b)]);

  test('pages are added, removed, and go with their paper', () async {
    await paper();
    await settle();
    final v = store.papers.single;
    expect([for (final p in v.pages) p.pdf], [false, true]);
    expect(await repo.paperBytes(v.pages.first.id), a);
    expect(await repo.paperBytesTotal(), 7);
    await repo.savePaper(PapersCompanion(id: Value(v.paper.id), name: const Value('Fridge')),
        remove: {v.pages.first.id});
    await settle();
    expect(store.papers.single.paper.name, 'Fridge');
    expect(store.papers.single.pages.single.pdf, isTrue);
    await repo.deletePaper(v.paper.id);
    await settle();
    expect(store.papers, isEmpty);
    expect(await repo.paperBytesTotal(), 0);
  });

  test('a paper outlives its loan', () async {
    final id = await loan();
    await repo.savePaper(PapersCompanion.insert(
        name: 'Sanction', kind: PaperKind.loan, loanId: Value(id), note: ''));
    await repo.deleteLoan(id);
    await settle();
    expect(store.papers.single.paper.loanId, isNull);
  });

  test('photos come back from a backup byte for byte', () async {
    await paper();
    final file = await BackupService(repo).export('correct horse');
    await repo.deletePaper(1);
    await BackupService(repo).import(file, 'correct horse');
    await settle();
    expect(await repo.paperBytes(store.papers.single.pages.first.id), a);
    expect(await repo.paperBytes(store.papers.single.pages.last.id), b);
  });

  test('reminders before a warranty ends and when a backup is due', () async {
    await paper(until: dateOf(2027, 1, 10));
    await settle();
    Iterable<Reminder> of(ReminderKind k) =>
        planReminders(store, now, 9).where((r) => r.target.kind == k);
    expect([for (final r in of(ReminderKind.paper)) r.at],
        [DateTime(2027, 1, 3, 9), DateTime(2027, 1, 10, 9)]);
    expect(of(ReminderKind.backup), isEmpty, reason: 'nothing to lose yet');
    await repo.setSetting('since', '2026-12-15');
    await entry(EntryKind.expense, 50, 'food');
    await settle();
    final due = store.backupDue!;
    expect(due.isAfter(now), isTrue);
    expect(of(ReminderKind.backup).first.at, DateTime(due.year, due.month, due.day, 9));
    await repo.setSetting('backupEvery', '0');
    await settle();
    expect(of(ReminderKind.backup), isEmpty);
  });

  test('the Excel file holds dates and numbers, and reads back', () async {
    await loan('Home / "A&B"');
    await entry(EntryKind.expense, 450, 'food', note: '=1+1 <tea>');
    await settle();
    final file = ReportService.excel(store);
    final rows = SheetFiles.read(file);
    expect(rows.length, 241, reason: 'the biggest sheet is the EMI plan');
    expect(rows[1].first, '1');
    expect(rows.first.first, 'No.');
  });

  FamilyShare other({String name = 'Our flat', String lender = 'HDFC', String person = 'Asha'}) =>
      FamilyShare(
          source: person,
          person: person,
          madeOn: dateOf(2026, 12, 10),
          owned: 1000000,
          otherDebt: 200000,
          months: const {'2026-12': (300000, 100000)},
          loans: [
            FamilyLoan(
                name: name,
                lender: lender,
                principal: 500000000,
                start: dateOf(2026, 11, 22),
                left: 499000000,
                rate: 8.5,
                emi: 100)
          ]);

  test('a joint loan is counted once, others are added', () async {
    await loan();
    await entry(EntryKind.income, 1000, 'salary');
    await repo.saveFamily(FamilyFilesCompanion.insert(
        source: 'Asha', person: 'Asha', madeOn: dateOf(2026, 12, 10), data: other().encode()));
    await settle();
    var h = Household.of(store, me: 'You');
    expect(h.loans.single.$2, ['You', 'Asha']);
    expect(h.loansLeft, 500000000);
    expect(h.month(now), (400000, 100000));
    expect(h.worth, 1000000 - 200000 - 500000000);
    await repo.saveFamily(FamilyFilesCompanion.insert(
        source: 'Asha',
        person: 'Asha',
        madeOn: dateOf(2026, 12, 12),
        data: other(lender: 'SBI').encode()));
    await settle();
    expect(store.family.length, 1, reason: 'a newer file replaces the old one');
    h = Household.of(store, me: 'You');
    expect(h.loans.length, 2);
  });

  test('a family file holds only what was chosen and no single entry', () async {
    await loan();
    await entry(EntryKind.expense, 450, 'food', note: 'secret gift');
    await settle();
    final all = FamilyShare.of(store, source: 's', person: 'Me', parts: FamilyPart.values.toSet());
    expect(all.encode(), isNot(contains('secret')));
    final back = FamilyShare.decode(all.encode());
    expect(back.loans.single.left, all.loans.single.left);
    expect(back.months, all.months);
    final some = FamilyShare.decode(
        FamilyShare.of(store, source: 's', person: 'Me', parts: {FamilyPart.loans}).encode());
    expect(some.owned, isNull);
    expect(some.months, isEmpty);
    expect(() => FamilyShare.decode('{"schema":6}'), throwsA(anything));
    final sealed = await BackupService(repo).sealText(all.encode(), 'correct horse');
    await expectLater(BackupService(repo).openText(sealed, 'wrong'), throwsA(anything));
    await expectLater(BackupService(repo).import(sealed, 'correct horse'),
        throwsA(isA<BackupException>()));
  });
}
