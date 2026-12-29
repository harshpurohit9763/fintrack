import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/core/utils/format.dart';
import 'package:fintrack/services/widget_summary.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/iou_controller.dart';
import 'package:fintrack/controllers/money_controller.dart';
import 'package:fintrack/controllers/planner_controller.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/card_bill.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/reminder_plan.dart';
import 'package:fintrack/services/report_service.dart';
import 'package:fintrack/controllers/split_controller.dart';
import 'package:fintrack/domain/income_split.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';

final now = dateOf(2026, 12, 27);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repository repo;
  late FinanceStore store;
  Future<void> settle() => Future.delayed(const Duration(milliseconds: 60));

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
  Future<void> entry(String c, int rupees, DateTime d,
          {EntryKind kind = EntryKind.expense, int? card, int? asset, String note = ''}) =>
      repo.saveEntry(EntriesCompanion.insert(
          kind: kind,
          amount: rupees * 100,
          categoryId: cat(c),
          date: d,
          note: note,
          mode: Value(card == null ? null : PaymentMode.creditCard),
          cardId: Value(card),
          assetId: Value(asset)));
  Future<void> card(int opening, {DateTime? on}) => repo.saveCard(CardsCompanion.insert(
      name: 'My card',
      opening: opening * 100,
      openedOn: on ?? dateOf(2026, 12, 1),
      statementDay: 15,
      dueDay: 5,
      reminderDays: '3,0'));
  Future<int> loan(String name, int rupees, double rate, int months,
          {int paid = 12, LoanCategory c = LoanCategory.home, int? parent}) =>
      repo.saveLoan(
          LoansCompanion.insert(
              name: name,
              lender: 'Bank',
              category: c,
              method: InterestMethod.reducing,
              rest: InterestRest.monthly,
              principal: rupees * 100,
              rate: rate,
              startDate: dateOf(2025, 12, 5),
              firstEmi: dateOf(2026, 1, 5),
              tenure: months,
              parentId: Value(parent),
              reminderDays: '1'),
          paidThrough: paid);

  test('card: purchases are spending, the bill payment is not', () async {
    await card(1000);
    await settle();
    await entry('Food', 999, dateOf(2026, 11, 20), card: 1);
    await entry('Food', 500, dateOf(2026, 12, 10), card: 1);
    await entry('Shopping', 300, dateOf(2026, 12, 20), card: 1);
    await entry('Food', 70, dateOf(2026, 12, 20));
    await settle();
    var b = store.cards.single.bill;
    expect(b.owed, 180000, reason: 'bought before the start date is already in the opening figure');
    expect(b.toPay, 150000);
    expect(b.unbilled, 30000);
    expect(b.dueOn, dateOf(2027, 1, 5));
    final spend = store.summary(now).spend, worth = store.netWorth;
    expect(spend, 87000);
    await repo.addCardPayment(1, 150000, now);
    await settle();
    b = store.cards.single.bill;
    expect((b.owed, b.toPay), (30000, 0));
    expect(store.summary(now).spend, spend);
    expect(store.netWorth, worth + 150000);
    expect(String.fromCharCodes(ReportService.csv(store)).contains('1500.00'), isFalse);
    await repo.deleteCard(1);
    await settle();
    expect(store.summary(now).spend, spend, reason: 'purchases outlive the card');
  });

  test('card dates: due day before or after the statement day, and month ends', () {
    CardBill at(DateTime d, int s, int due) => cardBill(
        opening: 0, openedOn: d, statementDay: s, dueDay: due, purchases: [], payments: [], now: d);
    expect(at(dateOf(2026, 12, 27), 31, 18).statementOn, dateOf(2026, 11, 30));
    expect(at(dateOf(2026, 12, 27), 31, 18).dueOn, dateOf(2026, 12, 18));
    expect(at(dateOf(2026, 12, 27), 5, 25).dueOn, dateOf(2026, 12, 25));
    expect(at(dateOf(2026, 3, 1), 31, 31).statementOn, dateOf(2026, 2, 28));
    expect(at(dateOf(2026, 3, 1), 31, 31).dueOn, dateOf(2026, 3, 31));
  });

  test('a card added after the due date is not late', () {
    CardBill on(DateTime d) => cardBill(
        opening: 500000,
        openedOn: dateOf(2026, 12, 27),
        statementDay: 5,
        dueDay: 8,
        purchases: [(dateOf(2026, 12, 28), 1000)],
        payments: [],
        now: d);
    expect((on(dateOf(2026, 12, 28)).owed, on(dateOf(2026, 12, 28)).toPay), (501000, 0));
    expect(on(dateOf(2027, 1, 6)).toPay, 501000);
    expect(on(dateOf(2027, 1, 6)).dueOn, dateOf(2027, 1, 8));
  });

  test('duplicates: same entry, and an EMI typed as an expense', () async {
    await loan('Home loan', 5000000, 8.5, 240);
    await entry('Food', 450, now);
    await settle();
    LedgerItem? find(int paise, String c, DateTime d, {int within = 0, int? except}) =>
        store.findDuplicate(
            kind: EntryKind.expense,
            amount: paise,
            categoryId: cat(c),
            date: d,
            withinDays: within,
            exceptId: except);
    expect(find(45000, 'Food', now), isNotNull);
    expect(find(45000, 'Food', now, except: store.entries.single.id), isNull);
    expect(find(45000, 'Travel', now), isNull);
    expect(find(45000, 'Food', dateOf(2026, 12, 26)), isNull);
    expect(find(45000, 'Food', dateOf(2026, 12, 22), within: 7), isNotNull);
    expect(find(4339100, 'Bills', dateOf(2026, 12, 6))!.isLoan, isTrue);
    expect(find(4339100, 'Bills', dateOf(2026, 12, 20)), isNull);
  });

  Future<void> rules(List<(String, double, bool, List<String>)> all) => repo.saveSplitRules([
        for (final (i, (name, p, emis, cats)) in all.indexed)
          SplitRule(id: i + 1, name: name, percent: p, emis: emis, categories: {...cats.map(cat)}),
      ]);
  const usual = [
    ('EMIs', 40.0, true, <String>[]),
    ('Savings', 20.0, false, <String>[]),
    ('Home', 10.0, false, ['Groceries', 'Bills']),
    ('Stocks', 15.0, false, <String>[]),
  ];

  test('1 lakh with 40/20/10/15 rules leaves 15,000 guilt-free, not 60,000', () async {
    await entry('Salary', 100000, dateOf(2026, 12, 1), kind: EntryKind.income);
    await loan('Home loan', 4000000, 8.5, 175, paid: 12);
    await settle();
    expect(store.guiltFree, isNull, reason: 'nothing is called safe before there are rules');
    await rules(usual);
    await settle();
    final s = store.guiltFree!;
    expect([for (final u in s.uses) u.share], [4000000, 2000000, 1000000, 1500000]);
    expect(s.uses.first.spent, inInclusiveRange(3900000, 4000000));
    expect((s.amount, s.days, s.perDay), (1500000, 5, 300000));
  });

  test('spending inside a rule is free, outside or over it is not', () async {
    await entry('Salary', 100000, dateOf(2026, 12, 1), kind: EntryKind.income);
    await rules(usual);
    await entry('Groceries', 6000, dateOf(2026, 12, 3));
    await settle();
    expect(store.guiltFree!.amount, 1500000);
    await entry('Food', 2000, dateOf(2026, 12, 4));
    await settle();
    expect(store.guiltFree!.amount, 1300000);
    await entry('Groceries', 5000, dateOf(2026, 12, 5));
    await settle();
    final s = store.guiltFree!;
    expect((s.uses[2].over, s.amount), (100000, 1200000));
    expect(store.insights.map((i) => i.title), contains(AppStrings.insRuleOver('Home')));
  });

  test('money still due counts once, before and after it is paid', () async {
    await loan('Home loan', 5000000, 8.5, 240, paid: 11);
    await entry('Salary', 200000, dateOf(2026, 12, 1), kind: EntryKind.income);
    for (final (amount, next) in [(1000, dateOf(2026, 12, 30)), (700, dateOf(2027, 1, 2))]) {
      await repo.addRecurring(RecurringsCompanion.insert(
          kind: EntryKind.expense,
          amount: amount * 100,
          categoryId: cat('Bills'),
          note: 'B$amount',
          day: next.day,
          nextDate: next));
    }
    await rules([('Savings', 10, false, [])]);
    await settle();
    final s = store.guiltFree!;
    expect(s.otherDue, 4339100 + 100000, reason: 'this month only');
    expect(s.amount, 18000000 - 4339100 - 100000);
    await repo.markPaidIfOpen(1, 12, dateOf(2026, 12, 5), now);
    await MoneyController(store).settle(store.comingUp.first, record: true, date: now);
    await settle();
    expect((store.guiltFree!.otherDue, store.guiltFree!.amount), (0, s.amount));
    await rules([('Savings', 10, false, []), ('EMIs', 25, true, ['Bills'])]);
    await settle();
    expect((store.guiltFree!.uses[1].used, store.guiltFree!.amount), (4439100, 13000000));
  });

  test('deleting a category moves its rule along with its entries', () async {
    await repo.addCategory('SIP', 'other');
    await repo.addCategory('Club', 'other');
    await settle();
    await rules([('Stocks', 15, false, ['SIP']), ('Home', 10, false, ['Club', 'Food'])]);
    await repo.deleteCategory(cat('SIP'), cat('Travel'));
    await repo.deleteCategory(cat('Club'), cat('Travel'));
    await settle();
    expect([for (final r in store.splitRules) r.categories], [
      {cat('Travel')},
      {cat('Food')}
    ]);
  });

  test('a rule named after EMIs or a category links itself until chosen by hand', () async {
    final f = SplitForm(store)..onInit();
    f.name.text = 'My EMIs';
    expect(f.emis.value, isTrue);
    f.name.text = 'travel';
    expect((f.emis.value, f.chosen.single), (false, cat('Travel')));
    f.toggle(cat('Travel'));
    f.name.text = 'Loan';
    expect((f.emis.value, f.chosen.length), (false, 0));
  });

  test('shares cannot pass 100%, and rules are in the backup', () async {
    await rules(usual);
    await settle();
    final f = SplitForm(store)..onInit();
    expect(f.free, 15);
    expect(f.options.map((c) => c.name), isNot(contains('Bills')));
    expect(f.emisFree, isFalse);
    f.name.text = 'Trips';
    f.percent.text = '16';
    expect(await f.save(), isFalse);
    expect(f.errors['percent'], AppStrings.errShareLeft('15%'));
    f.percent.text = '15';
    expect(f.errors, isEmpty);
    final data = await repo.dump();
    await repo.saveSplitRules([]);
    await repo.restore(data, schema: db.schemaVersion);
    await settle();
    expect(SplitRule.encode(store.splitRules), contains('Stocks'));
    expect(store.unclaimedShare, 15);
  });

  Future<int> bill(String name, int rupees, DateTime next, {int every = 1, bool varies = true}) =>
      repo.addRecurring(RecurringsCompanion.insert(
          kind: EntryKind.expense,
          amount: rupees * 100,
          categoryId: cat('Bills'),
          note: name,
          day: next.day,
          nextDate: next,
          everyMonths: Value(every),
          varies: Value(varies)));

  test('a varying bill is held at the average of its last 3 real amounts', () async {
    final id = await bill('Light', 1500, dateOf(2026, 9, 10));
    await entry('Salary', 100000, dateOf(2026, 12, 1), kind: EntryKind.income);
    await rules([('Bills', 10, false, ['Bills'])]);
    await settle();
    Recurring light() => store.recurrings.single;
    expect(store.estimate(light()), 150000);
    final money = MoneyController(store);
    for (final (rupees, m) in [(9000, 9), (1000, 10), (2000, 11)]) {
      await money.settle(light(), record: true, amount: rupees * 100, date: dateOf(2026, m, 12));
      await settle();
    }
    expect(store.estimate(light()), 400000);
    expect((light().nextDate, light().amount), (dateOf(2026, 12, 10), 150000));
    expect(store.guiltFree!.uses.single.due, 400000);
    expect(store.guiltFree!.amount, 9000000);
    await money.settle(light(), record: true, amount: 1200000, date: dateOf(2026, 12, 12));
    await settle();
    expect(store.estimate(light()), 500000, reason: 'the oldest of four drops out');
    final u = store.guiltFree!.uses.single;
    expect((u.spent, u.due, store.guiltFree!.amount), (1200000, 0, 8800000));
    expect(store.entries.where((e) => e.recurringId == id).length, 4);
  });

  test('bills every 2, 3 and 12 months fall due only then', () async {
    await bill('Gas', 1100, dateOf(2026, 12, 30), every: 2);
    await bill('WiFi', 3000, dateOf(2027, 1, 31), every: 3);
    await bill('House tax', 12000, dateOf(2027, 6, 1), every: 12);
    await settle();
    expect(store.billsDue, {cat('Bills'): 110000});
    expect(store.billsPerMonth(), 55000 + 100000 + 100000);
    final money = MoneyController(store);
    for (final r in [...store.recurrings]) {
      await money.settle(r, record: false);
    }
    await settle();
    expect({for (final r in store.recurrings) r.note: r.nextDate}, {
      'Gas': dateOf(2027, 2, 28),
      'WiFi': dateOf(2027, 4, 30),
      'House tax': dateOf(2028, 6, 1),
    });
    final gas = store.recurrings.firstWhere((r) => r.note == 'Gas');
    expect(FinanceStore.nextAfter(gas, gas.nextDate), dateOf(2027, 4, 30));
  });

  test('the widget says exactly what the app says', () async {
    await settle();
    var w = widgetSummary(store, 'dark');
    expect((w['theme'], w['day'], w['tone'], w['amount']), ('dark', '2026-12-27', 'plain', '₹0'));
    expect([w['emiPart'], w['outPart'], w['dueTitle']], everyElement(isNull));

    await entry('Salary', 100000, dateOf(2026, 12, 1), kind: EntryKind.income);
    await entry('Food', 25000, dateOf(2026, 12, 2));
    await bill('Gas', 1100, dateOf(2026, 12, 30), every: 2);
    await bill('WiFi', 3000, dateOf(2026, 12, 20), varies: false);
    await settle();
    w = widgetSummary(store, 'system');
    expect((w['amount'], w['tone'], w['subLasts']), ('₹75,000', 'plain', '1'));
    expect((w['emiPart'], w['outPart'], w['left']), ('0', '250', '₹75,000'));
    expect((w['dueTitle'], w['dueAmount']), ('WiFi, was due 20 Dec', '₹3,000'));

    await rules([('Food', 10, false, ['Food'])]);
    await settle();
    w = widgetSummary(store, 'system');
    expect((w['amount'], w['tone']), (Fmt.money(store.guiltFree!.amount), 'good'));
    expect((w['label'], w['subLasts']), (AppStrings.guiltFree, '0'));

    await entry('Food', 90000, dateOf(2026, 12, 3));
    await settle();
    w = widgetSummary(store, 'system');
    expect((w['label'], w['tone'], w['sub']), (AppStrings.overBy, 'over', ''));
    expect((w['left'], w['outPart']), ('₹0', '1000'));
  });

  test('a yearly bill is still reminded about', () async {
    final id = await bill('House tax', 12000, dateOf(2027, 6, 1), every: 12);
    await repo.editRecurring(id, const RecurringsCompanion(reminderDays: Value('1,0')));
    await settle();
    final plan = planReminders(store, DateTime(2026, 12, 27, 12), 9);
    expect(plan.map((r) => r.at), [DateTime(2027, 5, 31, 9), DateTime(2027, 6, 1, 9)]);
    expect(plan.first.body, contains('About ₹12,000'));
  });

  test('an overspent rule draws on the chosen rule first, then guilt-free', () async {
    await entry('Salary', 100000, dateOf(2026, 12, 1), kind: EntryKind.income);
    await entry('Bills', 15000, dateOf(2026, 12, 2));
    Future<void> set(int? from, double savings) async {
      await repo.saveSplitRules([
        SplitRule(id: 1, name: 'Bills', percent: 10, categories: {cat('Bills')}, coverFrom: from),
        SplitRule(id: 2, name: 'Savings', percent: savings),
      ]);
      await settle();
    }

    await set(null, 20);
    expect(store.guiltFree!.amount, 7000000 - 500000);
    await set(2, 20);
    var s = store.guiltFree!;
    expect((s.amount, s.uses[0].covered, s.uses[1].left), (7000000, 500000, 1500000));
    await set(2, 3);
    s = store.guiltFree!;
    expect((s.amount, s.uses[0].shortfall, s.uses[1].left), (8700000 - 200000, 200000, 0));
    await set(9, 20);
    expect(store.guiltFree!.amount, 6500000, reason: 'an unknown rule falls back');
    await repo.saveSplitRules([for (final r in store.splitRules) r.forgetRule(9)]);
    await settle();
    expect(store.splitRules.first.coverFrom, isNull);
  });

  test('two rules cannot spend the same leftover', () {
    const rules = [
      SplitRule(id: 1, name: 'A', percent: 10, categories: {1}, coverFrom: 3),
      SplitRule(id: 2, name: 'B', percent: 10, categories: {2}, coverFrom: 3),
      SplitRule(id: 3, name: 'C', percent: 10),
    ];
    final s = IncomeSplit.of(
        rules: rules,
        income: 1000,
        spent: {1: 180, 2: 150},
        due: {},
        emiSpent: 0,
        emiDue: 0,
        days: 1);
    expect([for (final u in s.uses) u.covered], [80, 20, 0]);
    expect((s.uses[2].left, s.amount), (0, 700 - 30));
    expect(s.amount + 330 + s.uses[2].left, 1000);
  });

  test('a share that is too small is pointed out, with bills spread over the year', () async {
    await bill('House tax', 24000, dateOf(2027, 6, 1), every: 12);
    for (final m in [10, 11]) {
      await entry('Salary', 100000, dateOf(2026, m, 1), kind: EntryKind.income);
      await entry('Bills', 5000, dateOf(2026, m, 3));
    }
    await rules([('Bills', 4, false, ['Bills'])]);
    await settle();
    expect(store.shareNeeded(store.splitRules.single), 7);
    await repo.setShare(1, 7);
    await settle();
    expect(store.splitRules.single.percent, 7);
    expect(store.shareNeeded(store.splitRules.single), isNull);
  });

  test('a new bill can be added before it first comes, and a repeat is linked', () async {
    final f = RecurringForm(store)..onInit();
    expect(await f.save(), isFalse);
    expect(f.errors.keys, containsAll(['amount', 'next', 'note']));
    expect((f.category.value!.name, f.varies.value), ('Bills', true));
    final e = EntryForm(store)..onInit();
    e.pickCategory(store.category(cat('Bills'))!);
    expect(e.varies.value, isTrue);
    e.pickCategory(store.category(cat('Food'))!);
    expect(e.varies.value, isFalse);
  });

  test('confirming a bill with another amount records it once', () async {
    await repo.addRecurring(RecurringsCompanion.insert(
        kind: EntryKind.expense,
        amount: 90000,
        categoryId: cat('Bills'),
        note: 'Power',
        day: 31,
        nextDate: dateOf(2026, 12, 31),
        reminderDays: const Value('1,0')));
    await settle();
    final plan = planReminders(store, DateTime(2026, 12, 27, 12), 9);
    expect(plan.map((r) => r.at).take(3),
        [DateTime(2026, 12, 30, 9), DateTime(2026, 12, 31, 9), DateTime(2027, 1, 30, 9)]);
    expect(plan.first.target.text, 'bill:1');
    await MoneyController(store).settle(store.comingUp.single,
        record: true, amount: 123400, date: now, keepAmount: true);
    await settle();
    expect(store.entries.single.amount, 123400);
    expect(store.recurrings.single.amount, 123400);
    expect(store.recurrings.single.nextDate, dateOf(2027, 1, 31));
    expect(store.comingUp, isEmpty);
  });

  test('typing a known description fills category and payment, not over a choice', () async {
    await card(0);
    await settle();
    await entry('Food', 300, dateOf(2026, 12, 2), card: 1, note: 'Swiggy');
    await entry('Groceries', 300, dateOf(2026, 12, 3), note: 'Swiggy Instamart');
    await settle();
    final f = EntryForm(store)..onInit();
    f.note.text = 'swi';
    expect(f.suggestions.map((e) => e.note), ['Swiggy Instamart', 'Swiggy']);
    expect(f.category.value, isNull);
    f.note.text = 'swiggy';
    expect(f.category.value!.name, 'Food');
    expect(f.mode.value, PaymentMode.creditCard);
    expect(f.card.value!.card.name, 'My card');
    expect(f.amount.text, isEmpty);
    final g = EntryForm(store)..onInit();
    g.pickCategory(store.category(cat('Travel'))!);
    g.pickMode(PaymentMode.cash);
    g.useSuggestion(store.entries.firstWhere((e) => e.note == 'Swiggy'));
    expect((g.category.value!.name, g.mode.value), ('Travel', PaymentMode.cash));
  });

  test('reminder button marks the EMI once and only if it is still that EMI', () async {
    final id = await loan('Home loan', 5000000, 8.5, 240);
    final due = dateOf(2027, 1, 5);
    await settle();
    final t = ReminderTarget.parse(planReminders(store, DateTime(2026, 12, 27, 12), 9).first.target.text)!;
    expect((t.kind, t.id, t.number, t.due), (ReminderKind.emi, id, 13, due));
    expect(ReminderTarget.parse('$id')!.id, id);
    expect(ReminderTarget.parse('nonsense:x'), isNull);
    await repo.markPaidIfOpen(id, 13, dateOf(2027, 1, 7), now);
    await settle();
    expect(store.loans.single.schedule.paidCount, 12);
    await repo.markPaidIfOpen(id, 13, due, now);
    await repo.markPaidIfOpen(id, 13, due, dateOf(2026, 12, 29));
    await settle();
    expect(store.loans.single.schedule.paidCount, 13);
    expect(store.loans.single.schedule.rows[12].paidOn, now);
    await repo.markPaidIfOpen(99, 1, due, now);
  });

  test('planner ranks loans by interest saved and stores nothing', () async {
    await loan('Home loan', 5000000, 8.5, 240);
    await loan('Personal', 300000, 14, 60, c: LoanCategory.personal);
    await settle();
    final p = PlannerController(store)..onInit();
    p.typed('1,00,000');
    final plans = p.plans;
    expect(plans.first.saved, greaterThan(plans.last.saved!));
    expect(plans.every((x) => x.months > 0 && x.saved! > 0), isTrue);
    final tool = FinanceTools(store).call('simulate_prepayment', {'loan': 'Home', 'amount': 100000});
    final home = plans.firstWhere((x) => x.view.loan.name == 'Home loan');
    expect((tool['if_emi_stays_and_tenure_drops'] as List).last,
        contains('saves ${Fmt.money(home.saved!)} interest'));
    p.effect.value = EmiEffect.changeEmi;
    expect(p.plans.firstWhere((x) => x.view.loan.name == 'Home loan').emi, lessThan(4339100));
    expect(p.plans.firstWhere((x) => x.view.loan.name == 'Home loan').saved, lessThan(home.saved!));
    p.typed('4,00,000');
    expect(p.plans.firstWhere((x) => x.view.loan.name == 'Personal').closes, isTrue);
    await settle();
    expect(store.loans.every((l) => l.events.isEmpty), isTrue);
  });

  test('lent and borrowed stay out of income and spending', () async {
    final f = IouForm(store)..onInit();
    f.person.text = 'Ravi';
    f.amount.text = '10,000';
    f.dueOn.value = dateOf(2027, 1, 10);
    expect(await f.save(), isTrue);
    await settle();
    expect(store.lentOut, 1000000);
    await repo.addIouPayment(1, 400000, now);
    await settle();
    expect(store.lentOut, 600000);
    expect(store.netWorth, 600000);
    expect(store.ledger(now), isEmpty);
    expect(planReminders(store, DateTime(2026, 12, 27, 12), 9).length, 2);
    final e = IouForm(store, store.ious.single)..onInit();
    e.amount.text = '3,000';
    expect(await e.save(), isFalse);
    await repo.addIouPayment(1, 600000, now);
    await settle();
    expect(store.ious.single.settled, isTrue);
    expect(planReminders(store, DateTime(2026, 12, 27, 12), 9), isEmpty);
  });

  test('property adds up its loan, top-up and rent', () async {
    final id = await loan('Home loan', 5000000, 8.5, 240);
    await loan('Top-up', 500000, 9, 60, c: LoanCategory.topUp, parent: id);
    await repo.saveAsset(AssetsCompanion.insert(
        name: 'Flat',
        type: AssetType.property,
        value: 800000000,
        valuedOn: now,
        growth: 5,
        note: '',
        loanId: Value(id)));
    await entry('Rent received', 20000, dateOf(2026, 12, 2), kind: EntryKind.income);
    await entry('Rent received', 20000, dateOf(2025, 12, 2), kind: EntryKind.income);
    await settle();
    expect(store.unlinkedRent, 2);
    await repo.linkRent(cat('Rent received'), 1);
    await settle();
    final v = store.property(store.assets.single);
    expect(v.loans.length, 2);
    expect(v.owed, store.totalOwed);
    expect(v.share, store.netWorth);
    expect((v.rentThisMonth, v.rentLastYear), (2000000, 2000000));
    await repo.deleteLoan(id);
    await settle();
    expect(store.assets.single.loanId, isNull);
  });

  test('financial year runs April to March and matches the schedule', () async {
    await loan('Home loan', 5000000, 8.5, 240);
    await repo.addEvent(LoanEventsCompanion.insert(
        loanId: 1,
        type: LoanEventType.prepayment,
        date: dateOf(2026, 6, 10),
        amount: const Value(10000000),
        effect: EmiEffect.changeTenure));
    await entry('Rent received', 20000, dateOf(2026, 3, 31), kind: EntryKind.income);
    await entry('Rent received', 21000, dateOf(2026, 4, 1), kind: EntryKind.income);
    await settle();
    final a = store.financialYear(2025), b = store.financialYear(2026);
    expect((a.rentTotal, b.rentTotal), (2000000, 2100000));
    final s = store.loans.single.schedule;
    expect(a.interest + b.interest, s.interestPaid);
    expect(a.principal + b.principal, 500000000 - s.outstanding);
    expect(a.interest + a.principal, 3 * 4339100);
    expect(store.financialYears, [2026, 2025]);
    expect((await ReportService.yearPdf(letOut: false, b)).length, greaterThan(1000));
  });

  test('backup carries the new records', () async {
    await card(1000);
    await settle();
    await entry('Food', 500, now, card: 1);
    await repo.addCardPayment(1, 20000, now);
    await repo.saveIou(IousCompanion.insert(
        kind: IouKind.borrowed, person: 'Asha', amount: 50000, date: now, note: ''));
    await repo.addIouPayment(1, 10000, now);
    await settle();
    final debt = store.totalDebt;
    final file = await BackupService(repo).export('correct horse');
    await repo.deleteCard(1);
    await repo.deleteIou(1);
    await BackupService(repo).import(file, 'correct horse');
    await settle();
    expect(store.totalDebt, debt);
    expect(store.cards.single.purchases.length, 1);
  });

  test('AI can read the new figures', () async {
    await card(1000);
    await entry('Salary', 100000, now, kind: EntryKind.income);
    await settle();
    Map<String, dynamic> ask() => FinanceTools(store).call('safe_to_spend_and_dues', {});
    expect(ask()['safe_to_spend'], contains('income rules'));
    await rules(usual);
    await settle();
    final r = ask();
    expect(r['safe_to_spend_this_month'], '₹15,000');
    expect((r['income_rules'] as List).first['share'], '40%, ₹40,000');
    expect(r['emis_still_due_this_month'], '₹0');
    expect((r['credit_cards'] as List).single['bill'], '₹1,000 due 5 Jan 2027');
  });
}
