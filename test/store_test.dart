import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/loan_controller.dart';
import 'package:fintrack/controllers/money_controller.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/utils/format.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/reminder_plan.dart';
import 'package:fintrack/services/report_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

final now = dateOf(2026, 12, 27);

LoansCompanion homeLoan() => LoansCompanion.insert(
      name: 'Home loan',
      lender: 'My bank',
      category: LoanCategory.home,
      method: InterestMethod.reducing,
      rest: InterestRest.monthly,
      principal: 500000000,
      rate: 8.5,
      startDate: dateOf(2025, 12, 5),
      firstEmi: dateOf(2026, 1, 5),
      tenure: 240,
      reminderDays: '7,1,0',
    );

Future<void> settle() => Future.delayed(const Duration(milliseconds: 60));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repository repo;
  late FinanceStore store;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
    store = FinanceStore(repo, clock: () => now)..onInit();
    if (!store.ready.value) await store.ready.stream.first;
  });
  tearDown(() async {
    store.onClose();
    await db.close();
  });

  int cat(String n) => store.categories.firstWhere((c) => c.name == n).id;
  Future<void> entry(String c, int rupees, DateTime d, [EntryKind k = EntryKind.expense]) =>
      repo.saveEntry(EntriesCompanion.insert(
          kind: k, amount: rupees * 100, categoryId: cat(c), date: d, note: ''));

  test('store becomes ready with locked defaults and three income types', () {
    expect(store.ready.value, isTrue);
    expect(store.categories.every((c) => c.locked), isTrue);
    expect(store.categoriesOf(EntryKind.income).length, 3);
  });

  test('EMI paid shows once in the month and never as a stored entry', () async {
    final id = await repo.saveLoan(homeLoan(), paidThrough: 12);
    await entry('Food', 5000, dateOf(2026, 12, 3));
    await entry('Salary', 100000, dateOf(2026, 12, 1), EntryKind.income);
    await settle();
    final m = store.summary(now);
    expect(m.emi, 4339100);
    expect(m.spend, 500000);
    expect(m.saved, 10000000 - 4339100 - 500000);
    expect(store.entries.length, 2);
    await repo.clearPayment(id, 12);
    await settle();
    expect(store.summary(now).emi, 0);
    expect(store.insights.any((i) => i.title == AppStrings.insOverdue('Home loan')), isTrue);
  });

  test('ROI form asks for a date and what changed, then backdates', () async {
    await repo.saveLoan(homeLoan(), paidThrough: 12);
    await settle();
    final before = store.loans.single.schedule;
    final f = LoanEventForm(store, store.loans.single, LoanEventType.rateChange);
    f.value.text = '9';
    expect(await f.save(), isFalse);
    expect(f.errors.keys, containsAll(['date', 'effect']));
    f.setDate(dateOf(2026, 8, 20));
    expect(f.previews[EmiEffect.changeEmi]!.emi, greaterThan(4339100));
    expect(f.previews[EmiEffect.changeTenure]!.count, greaterThan(240));
    f.effect.value = EmiEffect.changeEmi;
    expect(await f.save(), isTrue);
    await settle();
    final after = store.loans.single.schedule;
    expect(after.rows[7].closing, before.rows[7].closing);
    expect(after.outstanding, isNot(before.outstanding));
    expect(store.summary(now).emi, after.rows[11].emi);
  });

  test('deleting a category moves its entries; locked ones stay', () async {
    await repo.addCategory('Pets', 'pets');
    await settle();
    await entry('Pets', 700, now);
    await repo.deleteCategory(cat('Pets'), cat('Other'));
    await repo.editCategory(cat('Food'), 'X', 'pets');
    await settle();
    expect(store.summary(now).buckets.single.name, 'Other');
    expect(store.categories.any((c) => c.name == 'Food'), isTrue);
  });

  test('repeating entry is recorded only when confirmed', () async {
    await repo.addRecurring(RecurringsCompanion.insert(
        kind: EntryKind.income,
        amount: 100,
        categoryId: cat('Salary'),
        note: '',
        day: 31,
        nextDate: dateOf(2026, 11, 30)));
    await settle();
    final m = MoneyController(store);
    await m.settle(store.toConfirm.single, record: false);
    await settle();
    expect(store.entries, isEmpty);
    expect(store.recurrings.single.nextDate, dateOf(2026, 12, 31));
  });

  test('reminders fall on the chosen days', () async {
    await repo.saveLoan(homeLoan(), paidThrough: 12);
    await settle();
    final plan = planReminders(store, DateTime(2026, 12, 27, 12), 9);
    expect(plan.first.at, DateTime(2026, 12, 29, 9));
    expect(plan[1].at, DateTime(2027, 1, 4, 9));
    expect(plan.length, 36);
  });

  test('backup round trip, wrong passphrase changes nothing', () async {
    await repo.saveLoan(homeLoan(), paidThrough: 12);
    await entry('Food', 5000, now);
    await settle();
    final owed = store.totalOwed;
    final b = BackupService(repo);
    final file = await b.export('correct horse');
    expect(String.fromCharCodes(file).contains('Home loan'), isFalse);
    await repo.deleteLoan(store.loans.single.loan.id);
    await settle();
    await expectLater(b.import(file, 'wrong pass'), throwsA(isA<BackupException>()));
    expect(store.entries.length, 1);
    await b.import(file, 'correct horse');
    await settle();
    expect(store.totalOwed, owed);
    expect(store.entries.length, 1);
  });

  test('database file is unreadable without the key', () async {
    final dir = Directory.systemTemp.createTempSync('fintrack_test');
    final f = File('${dir.path}/t.db');
    final e = AppDatabase.encrypted(f, 'aa' * 32);
    await Repository(e).setSetting('secret', 'findme');
    await e.close();
    expect(String.fromCharCodes(f.readAsBytesSync()).contains('findme'), isFalse);
    expect(String.fromCharCodes(f.readAsBytesSync().take(15)), isNot('SQLite format 3'));
    final plain = raw.sqlite3.open(f.path);
    expect(() => plain.select('SELECT * FROM settings'), throwsA(isA<raw.SqliteException>()));
    plain.close();
    final again = AppDatabase.encrypted(f, 'aa' * 32);
    expect((await Repository(again).settings().first)['secret'], 'findme');
    await again.close();
    dir.deleteSync(recursive: true);
  });

  test('AI tools return finished figures', () async {
    await repo.saveLoan(homeLoan(), paidThrough: 12);
    await entry('Food', 5000, now);
    await settle();
    final t = FinanceTools(store);
    final p = t.call('simulate_prepayment', {'loan': 'home', 'amount': 100000});
    expect((p['if_emi_stays_and_tenure_drops'] as List).last, contains('saves ₹'));
    expect(t.call('loan_balance_in_month', {'month': '2028-12'})['pending'], startsWith('₹'));
    expect((t.call('month_summary', {})['categories'] as List).length, 2);
    expect(t.call('simulate_rate_change', {'new_rate': '9%'})['loan'], 'Home loan');
    // Asked about a later year, today's balance is never the answer.
    t.question = 'How much will be pending on my loan by the end of 2030?';
    final then = t.call('loan_balance_in_month', {'month': '2030-12'});
    expect(t.call('loans_today', {}), then);
    expect(then['month'], 'December 2030');
    expect(then['pending'], isNot(then['pending_today']));
    t.question = 'How much do I owe right now?';
    expect(t.call('loans_today', {})['total_pending'], isNotNull);
    // A dearer rate is a cost and a cheaper one a saving, never the reverse.
    for (final (rate, words) in [(20, 'MORE interest. Nothing is saved'), (2, 'saves ₹')]) {
      final r = t.call('simulate_rate_change', {'new_rate': rate});
      expect((r['if_emi_changes'] as List).last, contains(words));
    }
    expect(t.call('nope', {})['error'], isNotNull);
  });

  test('CSV neutralises formulas; money parses in Indian grouping', () async {
    await repo.saveEntry(EntriesCompanion.insert(
        kind: EntryKind.expense, amount: 100, categoryId: cat('Food'), date: now, note: '=1+1'));
    await settle();
    expect(String.fromCharCodes(ReportService.csv(store)), contains("\"'=1+1\""));
    expect(Fmt.parseMoney('25,00,000.50'), 250000050);
    expect(Fmt.money(250000000), '₹25,00,000');
  });

  test('an error goes away when its own field is fixed', () async {
    final f = EntryForm(store)..onInit();
    expect(await f.save(), isFalse);
    expect(f.errors.keys, ['amount', 'category']);
    f.amount.text = '120';
    expect(f.errors.keys, ['category']);
    f.category.value = store.categories.first;
    await settle();
    expect(f.errors, isEmpty);
  });
}
