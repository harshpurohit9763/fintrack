import 'dart:math' as math;

import '../core/utils/dates.dart';
import 'enums.dart';
import 'loan_engine.dart';

/// What a loan looks like once [date] has passed, prepayments that day included.
int balanceAfter(LoanSchedule s, DateTime date) {
  for (final r in s.rows) {
    if (r.due.isAfter(date)) return r.opening;
  }
  return s.neverEnds && s.rows.isNotEmpty ? s.rows.last.closing : 0;
}

/// Interest in EMIs still open that fall due by [date].
int interestUntil(LoanSchedule s, DateTime date) => s.rows
    .where((r) =>
        (r.status == EmiStatus.pending || r.status == EmiStatus.upcoming) &&
        !r.due.isAfter(date))
    .fold(0, (t, r) => t + r.interest);

/// Paying [monthly] on top of the EMIs, one loan at a time in the order given.
/// When a loan closes, the amount and that loan's EMI move to the next one, so
/// the same money goes out every month whichever loan is first. Without that,
/// the ways could not be compared fairly.
class ExtraPlan {
  ExtraPlan._(this.before, this.after, this.now, this.used);
  final List<LoanSchedule> before, after;
  final DateTime now;

  /// Paid extra by date.
  final List<(DateTime, int)> used;

  /// With [together], open loans share the amount equally instead.
  factory ExtraPlan.of(List<LoanTerms> loans, int monthly, DateTime now,
      {bool together = false}) {
    final before = [for (final t in loans) LoanEngine.build(t, now)];
    final after = [...before];
    final paid = <(DateTime, int)>[];
    // Whole months, as loans fall due on different days.
    bool open(int j, DateTime d) => !after[j].rows.last.due.monthStart.isBefore(d.monthStart);
    bool closing(int j, DateTime d) => after[j].rows.last.due.monthStart == d.monthStart;
    int emi(int j) => before[j].next?.emi ?? 0;
    // What a loan did not need of its EMI and extra in the month it closes.
    final spare = List.filled(loans.length, 0);
    // Every way starts in the same month, also when a loan's EMI for that
    // month is already paid or its first EMI is still to come.
    final start = _start(before);
    // Each loan depends on when the others end, so it takes a pass per loan.
    for (var pass = 0; pass <= loans.length + 1; pass++) {
      paid.clear();
      for (var i = 0; i < loans.length; i++) {
        final events = <LoanEventInput>[];
        final from = loans[i].firstEmi, last = before[i].rows.last.due;
        for (var m = (start.year - from.year) * 12 + start.month - from.month;; m++) {
          final due = addMonths(from, m, anchorDay: from.day);
          if (due.isAfter(last)) break;
          final day = due.isBefore(now) ? now : due;
          final others = [for (var j = 0; j < loans.length; j++) if (j != i) j];
          final left = others.where((j) => open(j, due));
          final pot = others
              .where((j) => !open(j, due))
              .fold(monthly, (s, j) => s + emi(j));
          final int amount;
          if (together) {
            final done = left.where((j) => closing(j, due));
            final rest = done.fold(0, (s, j) => s + spare[j]);
            amount = pot ~/ (left.length + 1) +
                (closing(i, due) ? 0 : rest ~/ (left.length - done.length + 1));
          } else {
            final ahead = left.where((j) => j < i);
            amount = ahead.isEmpty
                ? pot
                : ahead.every((j) => closing(j, due))
                    ? spare[ahead.last]
                    : 0;
          }
          if (amount > 0) {
            events.add(LoanEventInput(
                type: LoanEventType.prepayment, date: day, amount: amount));
          }
        }
        final t = loans[i];
        after[i] = LoanEngine.build(
            LoanTerms(
                principal: t.principal,
                rate: t.rate,
                start: t.start,
                firstEmi: t.firstEmi,
                tenure: t.tenure,
                emiOverride: t.emiOverride,
                method: t.method,
                rest: t.rest,
                events: [...t.events, ...events],
                payments: t.payments),
            now);
        final end = after[i].rows.last;
        spare[i] = 0;
        for (final e in events) {
          final month = e.date.monthStart, ends = end.due.monthStart;
          if (month.isAfter(ends)) break;
          final needed = month == ends ? math.min(e.amount, end.closing) : e.amount;
          if (month == ends) spare[i] = math.max(0, emi(i) - end.emi) + e.amount - needed;
          if (needed > 0) paid.add((e.date, needed));
        }
      }
    }
    return ExtraPlan._(before, after, now, paid);
  }

  static int _sum(List<LoanSchedule> l, int Function(LoanSchedule) f) =>
      l.fold(0, (s, x) => s + f(x));

  /// Interest not paid over the whole life of the loans.
  int get saved => _sum(before, (s) => s.interestAhead) - _sum(after, (s) => s.interestAhead);
  DateTime get endsBefore => _last(before);
  DateTime get endsAfter => _last(after);
  static DateTime _last(List<LoanSchedule> l) =>
      l.map((s) => s.rows.last.due).reduce((a, b) => a.isAfter(b) ? a : b);

  int pendingBefore(DateTime d) => _sum(before, (s) => balanceAfter(s, d));
  int pendingAfter(DateTime d) => _sum(after, (s) => balanceAfter(s, d));
  int savedBy(DateTime d) =>
      _sum(before, (s) => interestUntil(s, d)) - _sum(after, (s) => interestUntil(s, d));
  int paidBy(DateTime d) =>
      used.where((u) => !u.$1.isAfter(d)).fold(0, (s, u) => s + u.$2);

  /// The day [n] EMIs and extra payments from now have been made.
  DateTime afterMonths(int n) {
    final start = _start(before);
    final first = before
        .expand((s) => s.rows)
        .map((r) => r.due)
        .where((d) => d.monthStart == start)
        .reduce((a, b) => a.isAfter(b) ? a : b);
    return addMonths(first, n - 1);
  }

  /// The month of the first EMI still open on any of the loans.
  static DateTime _start(List<LoanSchedule> l) => l
      .expand((s) => s.rows)
      .where((r) => r.status == EmiStatus.pending)
      .map((r) => r.due.monthStart)
      .reduce((a, b) => a.isBefore(b) ? a : b);
}
