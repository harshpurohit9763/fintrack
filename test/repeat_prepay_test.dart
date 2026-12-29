// Repeating prepayments: the figures shown, and that money is counted only
// once it is confirmed, and only once.
import 'dart:math' as math;

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/loan_controller.dart';
import 'package:fintrack/controllers/planner_controller.dart';
import 'package:fintrack/controllers/prepay_controller.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/utils/format.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/loan_engine.dart';
import 'package:fintrack/domain/prepay_rule.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/reminder_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = dateOf(2026, 12, 27);

  LoanTerms loan({double rate = 8.3, int? emi, InterestMethod method = InterestMethod.reducing}) =>
      LoanTerms(
          principal: 500000000,
          rate: rate,
          start: dateOf(2026, 12, 5),
          firstEmi: dateOf(2027, 1, 5),
          tenure: 240,
          emiOverride: emi,
          method: method);
  PrepayRule rule(int amount,
          {int every = 1,
          double stepUp = 0,
          DateTime? next,
          DateTime? ends,
          EmiEffect effect = EmiEffect.changeTenure}) =>
      PrepayRule(
          amount: amount,
          start: next ?? dateOf(2027, 1, 5),
          next: next ?? dateOf(2027, 1, 5),
          day: (next ?? dateOf(2027, 1, 5)).day,
          every: every,
          ends: ends,
          stepUp: stepUp,
          effect: effect);

  /// A plain month by month loan, written apart from the engine. The extra is
  /// paid on the EMI date.
  ({int months, double interest, double extra}) byHand(double Function(int month) extraIn) {
    const r = 8.3 / 1200;
    final emi = LoanEngine.emiFor(500000000, 8.3, 240) / 1;
    var bal = 500000000.0, interest = 0.0, extra = 0.0, n = 0;
    while (bal > 0.5) {
      n++;
      final i = bal * r;
      interest += i;
      bal = math.max(0, bal + i - emi);
      final x = math.min(bal, extraIn(n));
      extra += x;
      bal -= x;
    }
    return (months: n, interest: interest, extra: extra);
  }

  test('monthly, yearly and rising extras match a loan worked out by hand', () {
    final plain = byHand((_) => 0);
    for (final (r, f) in <(PrepayRule, double Function(int))>[
      (rule(1000000), (_) => 1000000),
      (rule(10000000, every: 12), (n) => n % 12 == 1 ? 10000000 : 0),
      (rule(1000000, stepUp: 10), (n) => 1000000 * math.pow(1.1, (n - 1) ~/ 12).toDouble()),
      (rule(1000000, ends: dateOf(2028, 12, 5)), (n) => n <= 24 ? 1000000 : 0),
    ]) {
      final p = PrepayForecast.of(loan(), [r], now), h = byHand(f);
      expect(monthsBetween(dateOf(2026, 12, 1), p.ends!), h.months);
      expect(p.saved!, closeTo(plain.interest - h.interest, 50000));
      expect(p.extra, closeTo(h.extra, 50000));
      expect(p.before.payoff, dateOf(2046, 12, 5));
    }
    final p = PrepayForecast.of(loan(), [rule(1000000)], now);
    expect(p.saved!, inInclusiveRange(208000000, 214000000));
    expect(p.months, inInclusiveRange(84, 86));
  });

  test('money in equals money owed, however the loan ends', () {
    for (final r in [
      rule(1000000),
      rule(1000000, next: dateOf(2027, 1, 20)),
      rule(100000000, every: 6),
      rule(100000000, every: 12, next: dateOf(2027, 6, 30)),
      rule(1000000, effect: EmiEffect.changeEmi),
    ]) {
      final p = PrepayForecast.of(loan(), [r], now);
      final emis = p.after.rows.fold(0, (s, x) => s + x.amount);
      final interest = p.after.rows.fold(0, (s, x) => s + x.interest);
      expect(emis + p.extra, 500000000 + interest);
      expect(p.saved, greaterThan(0));
      expect(p.ends!.isAfter(p.before.payoff!), isFalse);
    }
  });

  test('a lower EMI instead keeps the end date and saves less', () {
    final t = PrepayForecast.of(loan(), [rule(1000000)], now);
    final e = PrepayForecast.of(loan(), [rule(1000000, effect: EmiEffect.changeEmi)], now);
    expect(e.saved!, lessThan(t.saved!));
    expect(e.after.rows[60].emi, lessThan(e.after.rows[0].emi));
  });

  test('extras can end a loan whose EMI never would', () {
    final t = loan(rate: 12, emi: 4000000);
    expect(LoanEngine.build(t, now).neverEnds, isTrue);
    final p = PrepayForecast.of(t, [rule(3000000)], now);
    expect((p.saved, p.months, p.curve.length), (null, 0, 0));
    expect(p.ends, isNotNull);
  });

  test('dates keep their day, and passed ones are not assumed paid', () {
    final r = rule(100, next: dateOf(2026, 10, 31));
    expect(r.payments().take(5).map((p) => p.$1), [
      dateOf(2026, 10, 31),
      dateOf(2026, 11, 30),
      dateOf(2026, 12, 31),
      dateOf(2027, 1, 31),
      dateOf(2027, 2, 28),
    ]);
    expect(rule(1000000, next: dateOf(2026, 12, 26), ends: dateOf(2026, 12, 26)).finished, isFalse);
    final p = PrepayForecast.of(
        loan(), [rule(1000000, next: dateOf(2026, 12, 26), ends: dateOf(2026, 12, 26))], now);
    expect((p.saved, p.extra), (0, 0));
  });

  group('stored', () {
    late AppDatabase db;
    late Repository repo;
    late FinanceStore store;
    Future<void> wait() => Future<void>.delayed(const Duration(milliseconds: 60));

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      repo = Repository(db);
      store = FinanceStore(repo, clock: () => now)..onInit();
      if (!store.ready.value) await store.ready.stream.first;
      await repo.saveLoan(
          LoansCompanion.insert(
              name: 'Home loan',
              lender: 'Bank',
              category: LoanCategory.home,
              method: InterestMethod.reducing,
              rest: InterestRest.monthly,
              principal: 500000000,
              rate: 8.3,
              startDate: dateOf(2025, 12, 5),
              firstEmi: dateOf(2026, 1, 5),
              tenure: 240,
              reminderDays: ''),
          paidThrough: 12,
          prepay: (id) => RepeatPrepaysCompanion.insert(
              loanId: id,
              amount: 1000000,
              startedOn: dateOf(2026, 12, 20),
              nextDate: dateOf(2026, 12, 20),
              day: 20,
              everyMonths: 1,
              effect: EmiEffect.changeTenure,
              reminderDays: '1,0'));
      await wait();
    });
    tearDown(() async {
      store.onClose();
      await db.close();
    });

    test('nothing changes until a payment is confirmed, then once only', () async {
      final v = store.loans.single, p = v.prepays.single;
      final owed = v.schedule.outstanding, out = store.summary(now).emi;
      expect(LoanEngine.build(v.terms, now).payoff, v.schedule.payoff);
      expect(store.prepaysDue.single.$2.id, p.id);
      expect(store.prepaysThisMonth, 1000000);
      expect(v.forecast!.ends!.isBefore(v.schedule.payoff!), isTrue);

      final next = FinanceStore.prepayRule(p).after(p.nextDate);
      final twice = await Future.wait([
        repo.settleRepeatPrepay(p, next, amount: 1000000),
        repo.settleRepeatPrepay(p, next, amount: 1000000),
      ]);
      expect(twice, [true, false]);
      await wait();
      final after = store.loans.single;
      expect(after.schedule.outstanding, owed - 1000000);
      expect(after.paidUnder(p).single.date, dateOf(2026, 12, 20));
      expect(store.summary(now).emi, out + 1000000);
      expect((store.prepaysDue.length, store.prepaysThisMonth), (0, 0));
      expect(after.prepays.single.nextDate, dateOf(2027, 1, 20));

      await repo.settleRepeatPrepay(after.prepays.single, dateOf(2027, 2, 20));
      await wait();
      expect(store.loans.single.events.length, 1);

      await repo.deleteRepeatPrepay(p.id);
      await wait();
      expect(store.loans.single.schedule.outstanding, owed - 1000000);
      expect((store.loans.single.prepays.length, store.loans.single.forecast), (0, null));
    });

    test('reminders, backup and the assistant know about it', () async {
      final r = planReminders(store, now, 9).where((r) => r.target.kind == ReminderKind.prepay);
      expect(r.map((x) => x.at.asDate), [
        dateOf(2027, 1, 19),
        dateOf(2027, 1, 20),
        dateOf(2027, 2, 19),
        dateOf(2027, 2, 20),
      ]);
      expect(ReminderTarget.parse(r.first.target.text)!.kind, ReminderKind.prepay);
      final loans = FinanceTools(store).call('loans_today', {})['loans'] as List;
      expect(loans.single['planned_extra_payments'], contains('₹10,000 every month'));
      expect(loans.single['ends'], contains(Fmt.monthYear(store.loans.single.forecast!.ends!)));
      expect(FinanceTools(store).look('loans_today', {}).blocks.length, 1);
      final dump = await repo.dump();
      await repo.restore(dump, schema: db.schemaVersion);
      await wait();
      expect(store.loans.single.prepays.single.amount, 1000000);
      await repo.deleteLoan(1);
      await wait();
      expect(await db.select(db.repeatPrepays).get(), isEmpty);
    });

    test('the form shows the outcome, checks input and keeps the yearly rise', () async {
      final v = store.loans.single;
      final f = RepeatPrepayForm(store, view: v)..onInit();
      expect(f.next.value, dateOf(2027, 1, 5));
      expect((f.forecast.value, f.validate()), (null, false));
      f.amount.text = '5000';
      f.stepUp.text = '10';
      f.changed();
      // Compared with the plan already there, not with no plan at all.
      expect(f.forecast.value!.before.payoff, v.forecast!.ends);
      expect(f.validate(), isTrue);
      f.untilLoanEnds.value = false;
      expect((f.validate(), f.errors.keys.single), (false, 'ends'));
      f.untilLoanEnds.value = true;
      f.stepUp.text = '60';
      expect((f.validate(), f.errors.keys.single), (false, 'stepUp'));
      f.stepUp.text = '10';
      await repo.saveRepeatPrepay(f.row(1));
      await wait();
      f.onClose();

      final p = store.loans.single.prepays.firstWhere((p) => p.stepUp == 10);
      final later = p.copyWith(nextDate: dateOf(2028, 1, 5));
      final edit = RepeatPrepayForm(store, view: v, editing: later)..onInit();
      expect(edit.amount.text, '5,500');
      edit.setNext(dateOf(2028, 2, 5));
      expect((edit.row(1).amount.value, edit.row(1).startedOn.value), (500000, dateOf(2027, 1, 5)));
      edit.amount.text = '7000';
      expect((edit.row(1).amount.value, edit.row(1).startedOn.value), (700000, dateOf(2028, 2, 5)));
      edit.onClose();
    });

    test('a new loan can start with one, and the planner agrees with it', () async {
      final f = LoanForm(store)..onInit();
      f.category.value = LoanCategory.car;
      f.lender.text = 'Other bank';
      f.amount.text = '5,00,000';
      f.rate.text = '9';
      f.tenure.text = '60';
      f.payExtra.value = true;
      f.setStart(dateOf(2026, 10, 10));
      expect(f.extra.next.value, dateOf(2027, 1, 10));
      f.extra.amount.text = '2000';
      f.changed();
      final shown = f.extra.forecast.value!;
      f.past.value = PastEmis.allPaid;
      await repo.saveLoan(
          LoansCompanion.insert(
              name: 'Car',
              lender: 'Other bank',
              category: LoanCategory.car,
              method: f.method.value,
              rest: f.rest.value,
              principal: 50000000,
              rate: 9,
              startDate: f.start.value!,
              firstEmi: f.firstEmi.value!,
              tenure: 60,
              reminderDays: ''),
          paidThrough: f.pastCount.value,
          prepay: f.extra.row);
      await wait();
      final v = store.loans.firstWhere((l) => l.loan.name == 'Car');
      expect((v.forecast!.saved, v.forecast!.ends), (shown.saved, shown.ends));
      await repo.deleteRepeatPrepay(v.prepays.single.id);
      await wait();
      final again = store.loans.firstWhere((l) => l.loan.name == 'Car');
      final p = PlannerController.repeat(again, 200000, 1, EmiEffect.changeTenure, now);
      expect((p.saved, p.payoff, p.extra), (shown.saved, shown.ends, shown.extra));
      f.onClose();
    });
  });
}
