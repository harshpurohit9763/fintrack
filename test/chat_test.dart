// Chat history, entry cards, monthly prepayment plans, expected income and
// bill dates.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/chat_controller.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/money_controller.dart';
import 'package:fintrack/controllers/settings_controller.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/theme/app_theme.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/utils/format.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/entry_draft.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/extra_plan.dart';
import 'package:fintrack/domain/income_split.dart';
import 'package:fintrack/domain/loan_engine.dart';
import 'package:fintrack/services/ai_service.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/lock_service.dart';
import 'package:fintrack/services/platform_service.dart';
import 'package:fintrack/services/reminder_plan.dart';
import 'package:fintrack/services/reminder_service.dart';
import 'package:flutter/material.dart' hide Column;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Value;

final now = dateOf(2026, 12, 27);

class NoReminders extends ReminderService {
  @override
  Future<bool> allowed() async => false;
  @override
  Future<void> sync(FinanceStore store, int hour) async {}
}

/// Answers from a script, through the real lookups.
class ScriptedAi extends AiService {
  ScriptedAi(super.tools);
  final seen = <String>[];
  @override
  bool get loaded => true;
  @override
  Stream<String> ask(String question,
      {String recent = '', required void Function(ToolResult) onLook}) async* {
    seen.add(recent);
    if (question.contains('boom')) throw StateError('no memory');
    tools.question = question;
    onLook(tools.look(
        question.contains('note') ? 'add_entries' : 'plan_monthly_extra', {'amount': 10000}));
    yield '**Pay the ';
    yield 'renovation loan** first.';
  }

  @override
  Future<void> unload() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repository repo;
  late FinanceStore store;
  late ChatController chat;
  Future<void> settle() => Future.delayed(const Duration(milliseconds: 80));

  ChatController open() => ChatController(
      ScriptedAi(FinanceTools(store)),
      PlatformService(),
      SettingsController(store, PlatformService(), NoReminders(), LockService(), BackupService(repo)))
    ..onInit();

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel(AppConstants.channel),
        (c) async => c.method == 'supportsAi' ? true : c.method == 'modelPath' ? '/m' : null);
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
    store = FinanceStore(repo, clock: () => now)..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    for (final (name, rupees, rate, months) in [
      ('Home loan', 5139178, 8.3, 420),
      ('Renovation loan', 593837, 9.05, 300)
    ]) {
      await repo.saveLoan(LoansCompanion.insert(
          name: name,
          lender: 'Bank',
          category: LoanCategory.home,
          method: InterestMethod.reducing,
          rest: InterestRest.monthly,
          principal: rupees * 100,
          rate: rate,
          startDate: dateOf(2026, 12, 5),
          firstEmi: dateOf(2027, 1, 5),
          tenure: months,
          reminderDays: ''));
    }
    await settle();
    chat = open();
    await settle();
  });
  tearDown(() async {
    chat.onClose();
    store.onClose();
    await db.close();
  });

  group('monthly plan', () {
    ExtraPlan plan(List<int> order, {bool together = false}) => ExtraPlan.of(
        [for (final i in order) store.loans[i].terms], 1000000, now,
        together: together);

    test('figures agree with working it out month by month', () {
      final p = plan([1, 0]);
      // Independent sums: the loan with the budget, and the other as it was.
      var ren = 593837.0, home = 5139178.0, renPlain = 593837.0;
      final renEmi = store.loans[1].schedule.next!.emi / 100;
      final homeEmi = store.loans[0].schedule.next!.emi / 100;
      var saved = 0.0;
      for (var m = 0; m < 12; m++) {
        saved += (renPlain - ren) * 9.05 / 1200;
        ren = ren * (1 + 9.05 / 1200) - renEmi - 10000;
        renPlain = renPlain * (1 + 9.05 / 1200) - renEmi;
        home = home * (1 + 8.3 / 1200) - homeEmi;
      }
      final year = p.afterMonths(12);
      expect(year, dateOf(2027, 12, 5));
      expect(p.paidBy(year), 12000000);
      expect(p.pendingAfter(year) / 100, closeTo(ren + home, 5));
      expect(p.pendingBefore(year) / 100, closeTo(renPlain + home, 5));
      expect(p.savedBy(year) / 100, closeTo(saved, 5));
      // What is pending falls by what was paid extra and the interest saved.
      expect(p.pendingBefore(year) - p.pendingAfter(year), closeTo(12000000 + p.savedBy(year), 10));
    });

    test('the budget moves on when a loan closes', () {
      final p = plan([1, 0]);
      final end = p.after[0].rows.last.due;
      expect(p.after[0].rows.length, lessThan(60));
      final moved = p.used.where((u) => u.$1.isAfter(end)).toList()
        // The very last one only pays what is left.
        ..removeLast();
      expect(moved, isNotEmpty);
      expect(p.after[1].rows.length, lessThan(p.before[1].rows.length));
      // The same money each month: the budget, and the EMI of a closed loan.
      final most = 1000000 + store.loans[1].schedule.next!.emi;
      expect(moved.every((u) => u.$2 == most), isTrue);
      final byDay = <DateTime, int>{};
      for (final u in p.used) {
        byDay[u.$1] = (byDay[u.$1] ?? 0) + u.$2;
      }
      expect(byDay.values.every((v) => v <= most), isTrue);
      final both = plan([1, 0], together: true);
      final each = <DateTime, int>{};
      for (final u in both.used) {
        each[u.$1] = (each[u.$1] ?? 0) + u.$2;
      }
      expect(each.values.every((v) => v <= most), isTrue);
      // With equal money each month, the higher rate first cannot lose.
      expect(p.saved, greaterThan(both.saved));
      expect(both.saved, greaterThan(plan([0, 1]).saved));
    });

    test('an EMI already paid or a different due day changes no ranking', () async {
      await repo.setPayment(2, 1, paidOn: now, amount: 500400);
      await repo.saveLoan(LoansCompanion.insert(
          name: 'Gold loan',
          lender: 'Bank',
          category: LoanCategory.home,
          method: InterestMethod.reducing,
          rest: InterestRest.monthly,
          principal: 20000000,
          rate: 12,
          startDate: dateOf(2026, 12, 20),
          firstEmi: dateOf(2027, 3, 20),
          tenure: 36,
          reminderDays: ''));
      await settle();
      for (final (order, first) in [([1, 0], 1), ([2, 1, 0], 2)]) {
        final best = plan(order), both = plan(order, together: true);
        final worst = plan(order.reversed.toList());
        final year = best.afterMonths(12);
        expect(year.monthStart, dateOf(2027, 12, 1));
        for (final p in [plan([1, 0]), plan([0, 1])]) {
          expect(p.paidBy(year.monthEnd), 12000000);
        }
        expect(best.saved, greaterThan(both.saved), reason: '$first');
        expect(both.saved, greaterThan(worst.saved), reason: '$first');
      }
    });

    test('the tool recommends whichever way saves the most', () {
      final r = FinanceTools(store).look('plan_monthly_extra', {'amount': 10000});
      final ways = [plan([1, 0]).saved, plan([0, 1]).saved, plan([1, 0], together: true).saved]..sort();
      expect(ways.last, plan([1, 0]).saved);
      expect(r.data['best_way'], contains('whole ₹10,000 on Renovation loan'));
      expect(r.data['what_happens'], contains('In total: interest saved ${Fmt.money(ways.last)}.'));
      expect((r.data['what_happens'] as List).first, contains('extra paid ₹1,20,000'));
      expect(r.blocks.length, 4);
      expect(r.next.length, 2);
      final one = FinanceTools(store).look('plan_monthly_extra', {'amount': 5000, 'loan': 'renovation'});
      expect((one.data['loans_now'] as List).length, 1);
      expect(FinanceTools(store).look('plan_monthly_extra', {'amount': 0}).data['error'], isNotNull);
    });

    test('a loan that never ends is left out', () async {
      await repo.addEvent(LoanEventsCompanion.insert(
          loanId: 1, type: LoanEventType.rateChange, date: now,
          effect: EmiEffect.customEmi, rate: const Value(30), newEmi: const Value(100000)));
      await settle();
      expect(store.loans.first.schedule.neverEnds, isTrue);
      final r = FinanceTools(store).look('plan_monthly_extra', {'amount': 10000});
      expect((r.data['loans_now'] as List).single['name'], 'Renovation loan');
    });

    test('balance after a date', () {
      final s = LoanEngine.build(store.loans[1].terms, now);
      expect(balanceAfter(s, now), s.outstanding);
      expect(balanceAfter(s, s.rows[4].due), s.rows[4].closing);
      expect(balanceAfter(s, s.rows.last.due), 0);
    });
  });

  test('every suggested question is a question', () {
    final all = [
      ...AppStrings.prompts,
      AppStrings.askOverspent,
      AppStrings.askCompare,
      AppStrings.askSafe,
      AppStrings.askExtra('₹5,000'),
      AppStrings.askOnce('₹1,00,000'),
    ];
    for (final q in all) {
      expect(chat.parser.looksLikeEntries(q), isFalse, reason: q);
    }
  });

  test('chats are kept, reopened, and deleted', () async {
    await chat.send('I have 10000 a month, which loan first?');
    expect(chat.messages.map((m) => m.mine), [true, false]);
    expect(chat.messages.last.text, '**Pay the renovation loan** first.');
    expect(chat.messages.last.extra.blocks.length, 4);
    final next = chat.messages.last.extra.next;
    expect(next.length, 2);
    await chat.send(next.first);
    expect((chat.ai as ScriptedAi).seen.last, contains('which loan first?'));
    expect(chat.messages.last.extra.next, isNot(contains(next.first)));
    await settle();
    chat.onClose();

    chat = open();
    await settle();
    expect(chat.messages.length, 4);
    expect(chat.messages[1].extra.blocks.length, 4);
    expect(chat.threads.single.title, 'I have 10000 a month, which loan first?');

    chat.newChat();
    expect(chat.messages, isEmpty);
    await chat.send('What if boom?');
    expect(chat.messages.last.failed, isTrue);
    await settle();
    expect(chat.threads.length, 2);
    await repo.deleteChats([chat.threads.first.id]);
    await settle();
    expect(chat.messages, isEmpty);
    expect(await db.select(db.chatLines).get(), hasLength(4));
  });

  test('chats travel in the backup, and an open one lets go after a restore', () async {
    final service = BackupService(repo);
    final before = await service.export('correct horse');
    await chat.send('Which loan first?');
    await settle();
    final after = await service.export('correct horse');
    await service.import(before, 'correct horse');
    await settle();
    expect(chat.threads, isEmpty);
    expect(chat.messages, isEmpty);
    await service.import(after, 'correct horse');
    await settle();
    expect(chat.threads.length, 1);
    // Still able to talk.
    await chat.send('Which loan first?');
    expect(chat.messages.last.failed, isFalse);
  });

  Widget app() => GetMaterialApp(theme: AppTheme.light, home: const SizedBox.expand());

  Future<void> drain(WidgetTester t, Future<Object?> f) async {
    var done = false;
    f.whenComplete(() => done = true);
    for (var i = 0; i < 80 && !done; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(done, isTrue);
    await t.runAsync(settle);
  }

  testWidgets('cards: nothing is saved until agreed, then each once', (t) async {
    await t.pumpWidget(app());
    await drain(t, chat.send(
        '₹50 train ticket, 20 rupees on Swiggy by UPI, ₹50 train ticket, 4848 as renovation emi, 500 refund from Amazon'));
    expect(chat.openDrafts.length, 5);
    expect(store.entries, isEmpty);
    expect((chat.ai as ScriptedAi).seen, isEmpty);

    // One on its own, one changed, one removed.
    final m = chat.messages.last;
    await drain(t, chat.addDraft(m, 1));
    expect(store.entries.single.mode, PaymentMode.upi);
    await drain(t, chat.addDraft(m, 1));
    expect(store.entries.length, 1);

    await drain(t, chat.send('correct, add it'));
    expect(chat.openDrafts, isEmpty);
    expect(store.entries.length, 4);
    expect(store.entries.where((e) => e.amount == 5000).length, 2);
    expect(store.entries.where((e) => e.kind == EntryKind.income).single.amount, 50000);
    // The EMI went to the loan, not into spending.
    final emi = store.loans[1].schedule.rows.first;
    expect((emi.isPaid, emi.paidOn, emi.amount), (true, now, 484800));
    expect(store.summary(now).spend, 12000);
    expect(store.summary(now).emi, 484800);
    expect(chat.messages.last.text, AppStrings.addedCount(4));

    // Agreeing again adds nothing.
    await drain(t, chat.addAll());
    expect(store.entries.length, 4);
    await t.runAsync(settle);
    chat.onClose();
    chat = open();
    await t.runAsync(settle);
    expect(chat.openDrafts, isEmpty);
    expect(chat.messages.expand((m) => m.extra.drafts).every((d) => d.state == DraftState.added), isTrue);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('cards: quick taps save each entry once', (t) async {
    await t.pumpWidget(app());
    await drain(t, chat.send('50 train, 80 tea, 90 snacks'));
    final m = chat.messages.last;
    await drain(
        t,
        Future.wait([
          chat.addDraft(m, 0),
          chat.addDraft(m, 0),
          chat.addDraft(m, 1),
          chat.removeDraft(m, 2),
          chat.addDraft(m, 1),
        ]));
    expect(store.entries.map((e) => e.amount).toList()..sort(), [5000, 8000]);
    expect(chat.messages.last.extra.drafts.map((d) => d.state),
        [DraftState.added, DraftState.added, DraftState.removed]);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('cards: a missing choice waits, a repeat is asked about', (t) async {
    await t.pumpWidget(app());
    await drain(t, chat.send('45000 emi, 80 tea'));
    expect(chat.parser.isComplete(chat.messages.last.extra.drafts.first), isFalse);
    await drain(t, chat.addAll());
    expect(store.entries.length, 1);
    expect(chat.openDrafts.length, 1);
    expect(chat.messages.last.text, AppStrings.addedSome(1, 1));
    final (m, i) = chat.openDrafts.single;
    await drain(t, chat.changeDraft(m, i,
        EntryDraft(kind: DraftKind.emi, amount: 4500000, date: now, loanId: 1)));
    await drain(t, chat.addAll());
    expect(store.loans.first.schedule.paidCount, 1);

    await drain(t, chat.send('80 tea'));
    final again = chat.addAll();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text(AppStrings.duplicateTitle), findsOneWidget);
    await t.tap(find.text(AppStrings.cancel));
    await t.pump(const Duration(milliseconds: 500));
    await drain(t, again);
    expect(store.entries.length, 1);
    expect(chat.messages.last.text, AppStrings.nothingAdded);
    await drain(t, chat.discardAll());
    expect(chat.openDrafts, isEmpty);
    // The AI can also ask for cards.
    await drain(t, chat.send('could you please note 90 chips?'));
    expect(chat.openDrafts.single.$1.extra.drafts.single.amount, 9000);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('expected income counts only once received', (t) async {
    await t.pumpWidget(app());
    final money = MoneyController(store);
    await t.runAsync(() async {
      await repo.saveSplitRules(const [SplitRule(id: 1, name: 'Savings', percent: 20)]);
      await repo.saveEntry(EntriesCompanion.insert(
          kind: EntryKind.income, amount: 10000000, categoryId: 13, date: now, note: ''));
      final f = EntryForm(store, kind: EntryKind.income, later: true)..onInit();
      f.amount.text = '5000';
      f.note.text = 'Reimbursement';
      f.pickCategory(store.categories.firstWhere(store.isOneTime));
      f.repeat.value = true;
      expect((f.canRepeat, f.repeats), (false, false));
      f.date.value = dateOf(2026, 12, 30);
      await settle();
      f.save();
      await settle();
    });
    await t.pump(const Duration(seconds: 4));
    expect(store.expected.single.amount, 500000);
    expect(store.recurrings, isEmpty);
    expect(store.summary(now).income, 10000000);
    expect(store.guiltFree!.amount, 8000000);
    expect(store.guiltFreeIfReceived!.amount, 8400000);
    final r = planReminders(store, now, 9).where((r) => r.target.kind == ReminderKind.income);
    expect(r.single.at, DateTime(2026, 12, 30, 9));
    expect(ReminderTarget.parse(r.single.target.text)!.kind, ReminderKind.income);

    // Moved to January: this month no longer waits for it.
    await t.runAsync(() async {
      await repo.saveExpected(ExpectedIncomesCompanion(
          id: Value(store.expected.single.id), date: Value(dateOf(2027, 1, 15))));
      await settle();
    });
    expect(store.expectedThisMonth, isEmpty);
    expect(store.guiltFreeIfReceived, isNull);

    final e = store.expected.single;
    await drain(t, money.receive(e, 480000, now));
    expect(store.expected, isEmpty);
    expect(store.summary(now).income, 10480000);
    // A second tap on an old card adds nothing.
    await t.runAsync(() async {
      await repo.receiveExpected(e, 480000, now);
      await settle();
    });
    expect(store.summary(now).income, 10480000);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('the next bill is counted from the last payment, else the bill date', (t) async {
    await t.pumpWidget(app());
    await t.runAsync(() async {
      final f = RecurringForm(store)..onInit();
      f.note.text = 'Gas';
      f.amount.text = '900';
      f.setEvery(2);
      expect(f.next.value, isNull);
      f.setBilledOn(dateOf(2026, 12, 10));
      expect(f.next.value, dateOf(2027, 2, 10));
      f.setLastPaid(dateOf(2026, 12, 31 - 1));
      expect(f.next.value, dateOf(2027, 2, 28));
      f.setEvery(3);
      expect(f.next.value, dateOf(2027, 3, 30));
      f.save();
      await settle();
    });
    await t.pump(const Duration(seconds: 4));
    final r = store.recurrings.single;
    expect((r.nextDate, r.day, r.everyMonths), (dateOf(2027, 3, 30), 30, 3));
    expect((store.lastPaid(r), r.billedOn), (dateOf(2026, 12, 30), dateOf(2026, 12, 10)));

    // A real payment takes over from the typed date.
    await t.runAsync(() async {
      await repo.settleRecurring(r, dateOf(2027, 6, 30), record: true, date: dateOf(2027, 3, 29));
      await settle();
    });
    expect(store.lastPaid(store.recurrings.single), dateOf(2027, 3, 29));

    // An expense that repeats: this payment is the last one.
    await t.runAsync(() async {
      final f = EntryForm(store)..onInit();
      f.amount.text = '1200';
      f.note.text = 'WiFi';
      f.pickCategory(store.categories.firstWhere(store.isBills));
      f.repeat.value = true;
      f.every.value = 3;
      f.billedOn.value = dateOf(2026, 12, 20);
      expect(f.nextOn, dateOf(2027, 3, 27));
      f.chosenNext.value = dateOf(2027, 3, 20);
      f.save();
      await settle();
    });
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 4));
    await t.pump(const Duration(seconds: 4));
    final w = store.recurrings.firstWhere((x) => x.note == 'WiFi');
    expect((w.nextDate, w.day, w.billedOn, store.lastPaid(w)),
        (dateOf(2027, 3, 20), 20, dateOf(2026, 12, 20), now));
  });

  test('model names', () {
    expect(Fmt.modelName('gemma-4-E2B-it.litertlm'), 'Gemma');
    expect(Fmt.modelName('Phi4-mini_q8.litertlm'), 'Phi');
    expect(Fmt.modelName('/x/qwen3-0.6B.task'), 'Qwen');
  });
}
