import 'dart:math' as math;

import '../core/constants/app_constants.dart';
import '../core/utils/dates.dart';
import 'enums.dart';
import 'extra_plan.dart';
import 'loan_engine.dart';

/// An extra payment that comes again and again.
class PrepayRule {
  const PrepayRule({
    required this.amount,
    required this.start,
    required this.next,
    required this.day,
    required this.every,
    this.ends,
    this.stepUp = 0,
    this.effect = EmiEffect.changeTenure,
  });

  /// Paise on [start]. Raised by [stepUp] percent each full year after it.
  final int amount;
  final DateTime start, next;

  /// Day of the month, kept where a month is long enough.
  final int day;
  final int every;
  final DateTime? ends;
  final double stepUp;
  final EmiEffect effect;

  /// In whole rupees once raised.
  int amountOn(DateTime d) {
    final years = monthsBetween(start, d) ~/ 12;
    if (years <= 0 || stepUp == 0) return amount;
    return (amount * math.pow(1 + stepUp / 100, years) / 100).round() * 100;
  }

  DateTime after(DateTime d) => addMonths(d, every, anchorDay: day);
  bool get finished => ends != null && next.isAfter(ends!);

  /// Payments still to come, up to [until] if given.
  Iterable<(DateTime, int)> payments({DateTime? until}) sync* {
    var d = next;
    for (var i = 0; i < AppConstants.maxInstalments; i++, d = after(d)) {
      if (ends != null && d.isAfter(ends!) || until != null && d.isAfter(until)) return;
      yield (d, amountOn(d));
    }
  }
}

/// A loan with and without repeating prepayments. Works on what is still to
/// come: a payment whose date has passed counts only once it is confirmed.
class PrepayForecast {
  PrepayForecast._(this.before, this.after, this.ends, this.extra, this.now);
  final LoanSchedule before, after;

  /// When the loan is over with the payments. Null if it never is.
  final DateTime? ends;

  /// Everything paid on top of the EMIs.
  final int extra;
  final DateTime now;

  /// [others] are payments already planned, on both sides of the comparison.
  factory PrepayForecast.of(LoanTerms terms, List<PrepayRule> rules, DateTime now,
      {List<PrepayRule> others = const []}) {
    List<LoanEventInput> events(List<PrepayRule> l) => [
          for (final r in l)
            for (final (d, a) in r.payments())
              if (!d.isBefore(now))
                LoanEventInput(
                    type: LoanEventType.prepayment, date: d, amount: a, effect: r.effect)
        ]..sort((a, b) => a.date.compareTo(b.date));
    final planned = events(others);
    final withPlanned = terms.withEvents(planned);
    final mine = events(rules);
    final before = LoanEngine.build(withPlanned, now);
    final after = LoanEngine.build(withPlanned.withEvents(mine), now);
    if (after.rows.isEmpty) return PrepayForecast._(before, after, null, 0, now);

    // The last EMI on the schedule may leave a sum that a prepayment before
    // the next due date clears, which ends the loan on that day.
    final last = after.rows.last;
    var extra = 0, left = last.closing;
    DateTime? cleared;
    final all = [for (final e in planned) (e, false), for (final e in mine) (e, true)]
      ..sort((a, b) => a.$1.date.compareTo(b.$1.date));
    for (final (e, own) in all) {
      final early = e.date.isBefore(last.due);
      if (!early && left <= 0) break;
      final used = early ? e.amount : math.min(e.amount, left);
      if (!early) {
        left -= used;
        cleared = e.date;
      }
      if (own) extra += used;
    }
    return PrepayForecast._(
        before, after, after.neverEnds ? null : cleared ?? last.due, extra, now);
  }

  /// Null when the loan would never end without the payments, or even with.
  int? get saved =>
      before.neverEnds || ends == null ? null : before.interestAhead - after.interestAhead;
  int get months =>
      before.payoff == null || ends == null ? 0 : monthsBetween(ends!, before.payoff!);

  /// Pending a year apart until the loan ends without the payments.
  List<(DateTime, int, int)> get curve {
    final end = before.payoff;
    if (end == null) return const [];
    final years = (monthsBetween(now, end) / 12).ceil();
    return [
      for (var i = 0; i <= years; i++)
        () {
          final d = i == years ? end : addMonths(now, 12 * i);
          return (
            d,
            i == 0 ? before.outstanding : balanceAfter(before, d),
            i == 0 ? before.outstanding : balanceAfter(after, d)
          );
        }()
    ];
  }
}
