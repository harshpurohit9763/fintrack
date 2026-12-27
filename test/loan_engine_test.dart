import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/domain/asset_projection.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/loan_engine.dart';
import 'package:flutter_test/flutter_test.dart';

Map<int, PaymentInput> paid(int n) => {for (var i = 1; i <= n; i++) i: const PaymentInput()};

LoanTerms home({
  List<LoanEventInput> events = const [],
  Map<int, PaymentInput> payments = const {},
  int? emi,
  InterestMethod method = InterestMethod.reducing,
  InterestRest rest = InterestRest.monthly,
}) =>
    LoanTerms(
      principal: 500000000,
      rate: 8.5,
      start: dateOf(2025, 12, 5),
      firstEmi: dateOf(2026, 1, 5),
      tenure: 240,
      emiOverride: emi,
      method: method,
      rest: rest,
      events: events,
      payments: payments,
    );

LoanEventInput roi(double r, DateTime d, EmiEffect e, [int? emi]) =>
    LoanEventInput(type: LoanEventType.rateChange, date: d, rate: r, effect: e, newEmi: emi);

void main() {
  final asOf = dateOf(2026, 12, 27);

  test('EMI and first row match the standard formula', () {
    final s = LoanEngine.build(home(), dateOf(2025, 12, 10));
    expect(s.rows.first.emi, 4339100);
    expect(s.rows.first.interest, 3541667);
    expect(s.rows.first.closing, 500000000 - (4339100 - 3541667));
    expect(s.rows.length, 240);
    expect(s.rows.last.closing, 0);
  });

  test('principal repaid always equals the amount borrowed', () {
    for (final rest in InterestRest.values) {
      final s = LoanEngine.build(home(rest: rest), dateOf(2025, 12, 10));
      expect(s.rows.fold<int>(0, (a, r) => a + r.principal), 500000000);
    }
  });

  test('backdated ROI: rows before the date do not move, rows after do', () {
    final base = LoanEngine.build(home(payments: paid(12)), asOf);
    final s = LoanEngine.build(
        home(payments: paid(12), events: [roi(9, dateOf(2026, 8, 5), EmiEffect.changeEmi)]), asOf);
    for (var i = 0; i < 8; i++) {
      expect(s.rows[i].closing, base.rows[i].closing);
      expect(s.rows[i].emi, base.rows[i].emi);
    }
    expect(s.rows[8].interest, (s.rows[8].opening * 9 / 1200).round());
    expect(s.rows[8].emi, greaterThan(base.rows[8].emi));
    expect(s.rows[8].amount, s.rows[8].emi, reason: 'paid EMIs follow the corrected EMI');
    expect(s.rows.length, 240);
    expect(s.outstanding, isNot(base.outstanding));
    expect(s.currentRate, 9);
    expect(s.vintage(s.rows[7]), EmiVintage.old);
    expect(s.vintage(s.rows[8]), EmiVintage.current);
  });

  test('changing tenure keeps the EMI and extends the loan', () {
    final s = LoanEngine.build(home(events: [roi(9, dateOf(2026, 8, 5), EmiEffect.changeTenure)]),
        dateOf(2025, 12, 10));
    expect(s.rows[8].emi, 4339100);
    expect(s.rows.length, greaterThan(240));
    expect(s.rows.last.closing, 0);
  });

  test('mid-period ROI splits the interest by days', () {
    final s = LoanEngine.build(home(events: [roi(10, dateOf(2026, 1, 20), EmiEffect.changeEmi)]),
        dateOf(2025, 12, 10));
    final o = s.rows[1].opening;
    expect(s.rows[1].interest, closeTo(o * 8.5 / 1200 * 15 / 31 + o * 10 / 1200 * 16 / 31, 1));
  });

  test('two rate changes, tenure then EMI', () {
    final s = LoanEngine.build(
        home(events: [
          roi(9, dateOf(2026, 3, 5), EmiEffect.changeTenure),
          roi(8, dateOf(2026, 9, 5), EmiEffect.changeEmi),
        ]),
        dateOf(2025, 12, 10));
    expect(s.rows.length, greaterThan(240));
    expect(s.rows[9].emi, lessThan(4339100));
    expect(s.rows.last.closing, 0);
  });

  test('EMI below the interest is flagged, not looped', () {
    final s = LoanEngine.build(
        home(events: [roi(14, dateOf(2026, 3, 5), EmiEffect.changeTenure)]), dateOf(2025, 12, 10));
    expect(s.neverEnds, isTrue);
    expect(s.payoff, isNull);
  });

  test('prepayment shortens the loan or lowers the EMI', () {
    LoanSchedule run(EmiEffect e) => LoanEngine.build(
        home(events: [
          LoanEventInput(
              type: LoanEventType.prepayment,
              date: dateOf(2026, 2, 10),
              amount: 50000000,
              effect: e)
        ]),
        dateOf(2025, 12, 10));
    final a = run(EmiEffect.changeTenure), b = run(EmiEffect.changeEmi);
    expect(a.rows.length, lessThan(240));
    expect(b.rows.length, 240);
    expect(b.rows[5].emi, lessThan(4339100));
    expect(a.interestAhead, lessThan(b.interestAhead));
  });

  test('unpaid past EMI is overdue; paying it late brings the balance back', () {
    final miss = LoanEngine.build(home(payments: paid(11)), asOf);
    expect(miss.overdue.single.number, 12);
    final late = LoanEngine.build(
        home(payments: {...paid(11), 12: PaymentInput(paidOn: dateOf(2026, 12, 20))}), asOf);
    expect(late.rows[11].status, EmiStatus.paidLate);
    expect(late.outstanding, miss.outstanding - 4339100);
    expect(late.rows.last.closing, 0);
    expect(late.next!.number, 13);
  });

  test('bank balance correction replaces the balance', () {
    final s = LoanEngine.build(
        home(payments: paid(12), events: [
          LoanEventInput(
              type: LoanEventType.correction, date: dateOf(2026, 12, 20), amount: 490000000)
        ]),
        asOf);
    expect(s.outstanding, 490000000);
  });

  test('simple interest is charged on the original amount', () {
    final s = LoanEngine.build(
        LoanTerms(
          principal: 12000000,
          rate: 10,
          start: dateOf(2026, 1, 1),
          firstEmi: dateOf(2026, 2, 1),
          tenure: 12,
          method: InterestMethod.flat,
        ),
        dateOf(2026, 1, 1));
    expect(s.rows.first.emi, 1100000);
    expect(s.rows.every((r) => r.interest == 100000), isTrue);
    expect(s.rows.length, 12);
    expect(s.rows.last.closing, 0);
  });

  test('due day 31 clamps and recovers', () {
    final s = LoanEngine.build(
        LoanTerms(
          principal: 10000000,
          rate: 12,
          start: dateOf(2025, 12, 31),
          firstEmi: dateOf(2026, 1, 31),
          tenure: 6,
        ),
        dateOf(2025, 12, 31));
    expect(s.rows[1].due, dateOf(2026, 2, 28));
    expect(s.rows[2].due, dateOf(2026, 3, 31));
  });

  test('zero-rate and 30-year loans finish on the last instalment', () {
    for (final (r, n) in [(0.0, 12), (10.0, 360), (8.35, 300), (16.0, 24)]) {
      final s = LoanEngine.build(
          LoanTerms(
            principal: 300000000,
            rate: r,
            start: dateOf(2026, 1, 1),
            firstEmi: dateOf(2026, 2, 1),
            tenure: n,
          ),
          dateOf(2026, 1, 1));
      expect(s.rows.length, inInclusiveRange(n - 1, n), reason: '$r% $n');
      expect(s.rows.last.closing, 0);
    }
  });

  test('25 lakh growing 5% a year', () {
    final p = projectAsset(250000000, 5, dateOf(2026, 12, 27), 3);
    expect(p.map((e) => e.value), [262500000, 275625000, 289406250]);
    expect(p.last.date, dateOf(2029, 12, 27));
  });
}
