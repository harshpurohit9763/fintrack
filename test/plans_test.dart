// Goals, the debt-free date, yearly costs and prepay or invest.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/utils/format.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/income_split.dart';
import 'package:fintrack/domain/loan_engine.dart';
import 'package:fintrack/domain/milestones.dart';
import 'package:fintrack/domain/prepay_or_invest.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/plain_answers.dart';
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
  Future<void> entry(EntryKind k, int rupees, String icon, DateTime d) => repo.saveEntry(
      EntriesCompanion.insert(
          kind: k, amount: rupees * 100, categoryId: cat(icon), date: d, note: ''));
  Future<int> loan(String name, int rupees, int months, {double rate = 8.5}) => repo.saveLoan(
      LoansCompanion.insert(
          name: name,
          lender: 'Bank',
          category: LoanCategory.home,
          method: InterestMethod.reducing,
          rest: InterestRest.monthly,
          principal: rupees * 100,
          rate: rate,
          startDate: dateOf(2026, 11, 20),
          firstEmi: dateOf(2026, 12, 20),
          tenure: months,
          reminderDays: ''));

  test('money in goals is not spending and only takes what rules have not kept aside', () async {
    await entry(EntryKind.income, 100000, 'salary', dateOf(2026, 12, 1));
    await repo.saveSplitRules(const [SplitRule(id: 1, name: 'Savings', percent: 20)]);
    await repo.saveGoal(
        GoalsCompanion.insert(name: 'Phone', kind: GoalKind.saving, target: 6000000),
        opening: 1000000,
        on: now);
    await settle();
    final id = store.goals.single.goal.id, worth = store.netWorth;
    expect(store.goals.single.saved, 1000000);
    expect(store.guiltFree!.amount, 8000000);
    await repo.moveGoal(id, 1500000, now);
    await settle();
    expect(store.guiltFree!.amount, 8000000, reason: 'inside the 20% kept aside');
    await repo.moveGoal(id, 1000000, now);
    await settle();
    expect(store.guiltFree!.amount, 7500000);
    expect(store.summary(now).out, 0);
    expect(store.netWorth, worth);
    await repo.moveGoal(id, -3000000, now);
    await settle();
    expect(store.guiltFree!.amount, 8500000, reason: '5,000 more came out than went in');
    expect(store.goals.single.saved, 500000);
  });

  test('an emergency fund follows usual costs, EMIs included', () async {
    for (final m in [9, 10, 11]) {
      await entry(EntryKind.expense, 30000, 'groceries', dateOf(2026, m, 5));
    }
    await loan('Home', 1000000, 120);
    await repo.saveGoal(GoalsCompanion.insert(
        name: '', kind: GoalKind.emergency, target: 0, months: const Value(6)));
    await settle();
    final emi = store.activeLoans.single.schedule.next!.emi;
    expect(store.goals.single.target, 6 * (3000000 + emi));
  });

  test('what a goal needs each month, and when it is reached at this pace', () async {
    await repo.saveGoal(GoalsCompanion.insert(
        name: 'Trip',
        kind: GoalKind.saving,
        target: 1200000,
        byDate: Value(dateOf(2027, 12, 15))));
    await settle();
    expect(store.goals.single.perMonth(now), 100000);
    await repo.moveGoal(store.goals.single.goal.id, 200000, now);
    await settle();
    expect(store.goals.single.expected(now), addMonths(now, 5));
  });

  test('yearly costs are spread, and what should be ready grows month by month', () async {
    await repo.addRecurring(RecurringsCompanion.insert(
        kind: EntryKind.expense,
        amount: 1200000,
        categoryId: cat('bills'),
        note: 'Insurance',
        day: 10,
        nextDate: dateOf(2027, 3, 10),
        everyMonths: const Value(12)));
    await settle();
    expect(store.yearlyPerMonth, 100000);
    expect(store.readyFor(store.yearlyCosts.single), 900000);
  });

  test('the debt-free date is the last loan, with milestones in order', () async {
    await loan('Home', 5000000, 240);
    await loan('Car', 500000, 48, rate: 9);
    await settle();
    final d = store.debtFree;
    expect(d.ends, store.loans.first.schedule.payoff);
    final dates = d.milestones.where((m) => !m.done).map((m) => m.date!).toList();
    expect([...dates]..sort(), dates);
    expect(d.milestones.last.kind, MilestoneKind.debtFree);
    final car = d.milestones.singleWhere((m) => m.kind == MilestoneKind.loanClosed);
    expect((car.loan, car.date), ('Car', store.loans.last.schedule.payoff));
    // Checked against the balances themselves.
    final half = d.milestones.singleWhere((m) => m.kind == MilestoneKind.half).date!;
    int owed(DateTime at) => store.loans.fold(0, (s, l) {
          final left = l.schedule.rows.where((r) => r.due.isAfter(at));
          return s + (left.isEmpty ? 0 : left.first.opening);
        });
    expect(owed(half), lessThanOrEqualTo(275000000));
    expect(owed(addMonths(half, -1).monthStart), greaterThan(275000000));
  });

  test('a loan that never ends has no debt-free date', () async {
    final id = await loan('Card', 100000, 24, rate: 36);
    await repo.saveLoan(LoansCompanion(id: Value(id), emiOverride: const Value(100000)));
    await settle();
    expect(store.debtFree.ends, isNull);
    expect(store.debtFree.next, isNull);
  });

  test('chat answers about goals, the debt-free date and investing', () async {
    final chat = PlainAnswers(FinanceTools(store));
    expect(chat.answer('How are my savings goals?')!.said, contains(AppStrings.plainNoGoals));
    await loan('Home', 5000000, 240);
    await repo.saveGoal(
        GoalsCompanion.insert(name: 'Trip', kind: GoalKind.saving, target: 1200000),
        opening: 300000,
        on: now);
    await settle();
    expect(chat.answer('How are my savings goals?')!.said,
        contains(AppStrings.plainGoal('Trip', '₹3,000', '₹12,000')));
    expect(chat.answer('When will I be debt free?')!.said,
        contains(Fmt.month(store.debtFree.ends!)));
    final r = chat.answer('Should I prepay 10,000 every month or invest it at 12%?')!;
    expect(r.said, contains('12%'));
    expect(r.blocks, isNotEmpty);
    expect(chat.answer('Should I prepay or invest?')!.said, AppStrings.askInvestAmount);
  });

  group('prepay or invest', () {
    LoanTerms terms({double rate = 9}) => LoanTerms(
        principal: 300000000,
        rate: rate,
        start: dateOf(2026, 12, 1),
        firstEmi: dateOf(2027, 1, 1),
        tenure: 180,
        method: InterestMethod.reducing,
        rest: InterestRest.monthly,
        events: const [],
        payments: const {});

    for (final monthly in [true, false]) {
      test('breaks even at the loan rate when gains are not taxed, monthly $monthly', () {
        final t = terms();
        final r = PrepayOrInvest.of(t, LoanEngine.build(t, now), now,
            amount: monthly ? 1000000 : 20000000, monthly: monthly);
        // 9% charged monthly is 9.38% a year.
        expect(r.breakEven(0), closeTo(9.38, monthly ? 0.02 : 0.1));
        expect(r.breakEven(12.5)!, greaterThan(9.38));
        expect(r.monthsEarlier, greaterThan(0));
        expect(r.ifPrepaid(6, 0), greaterThan(r.ifInvested(6, 0)));
        expect(r.ifPrepaid(13, 0), lessThan(r.ifInvested(13, 0)));
        // With no return at all, the gap is exactly the interest saved.
        expect(r.ifPrepaid(0, 0) - r.ifInvested(0, 0), closeTo(r.interestSaved, 300));
      });
    }
  });
}
