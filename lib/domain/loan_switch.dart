import '../core/utils/dates.dart';
import 'enums.dart';
import 'extra_plan.dart';
import 'loan_engine.dart';

/// What stays the same when a loan moves to a new rate.
enum SwitchKeep { emi, endDate, newTenure }

/// A loan as it is against the same balance at another rate, with what the
/// move costs. Works for another bank and for a cheaper rate at the same bank.
class LoanSwitch {
  const LoanSwitch._(this.before, this.after, this.charges, this._now);
  final LoanSchedule before, after;

  /// Paid once, in paise.
  final int charges;
  final DateTime _now;

  /// Only loans whose interest falls as they are repaid, and that do end, can
  /// be compared.
  static bool fits(LoanTerms t, LoanSchedule s) =>
      t.method == InterestMethod.reducing && !s.closed && !s.neverEnds && s.next != null;

  /// [months] is the new tenure, for [SwitchKeep.newTenure].
  static LoanSwitch of(LoanTerms t, LoanSchedule before, DateTime now,
      {required double rate,
      required int charges,
      SwitchKeep keep = SwitchKeep.emi,
      int? months}) {
    // ROI changes still ahead belong to the old loan.
    final kept = LoanTerms(
      principal: t.principal,
      rate: t.rate,
      start: t.start,
      firstEmi: t.firstEmi,
      tenure: t.tenure,
      emiOverride: t.emiOverride,
      method: t.method,
      rest: t.rest,
      payments: t.payments,
      events: [
        for (final e in t.events)
          if (e.type != LoanEventType.rateChange || e.date.isBefore(now)) e
      ],
    );
    final after = LoanEngine.build(
        kept.withEvent(LoanEventInput(
            type: LoanEventType.rateChange,
            date: now,
            rate: rate,
            effect: switch (keep) {
              SwitchKeep.emi => EmiEffect.changeTenure,
              SwitchKeep.endDate => EmiEffect.changeEmi,
              SwitchKeep.newTenure => EmiEffect.customEmi,
            },
            newEmi: keep == SwitchKeep.newTenure
                ? LoanEngine.emiFor(before.outstanding, rate, months!)
                : null)),
        now);
    return LoanSwitch._(before, after, charges, now);
  }

  int get interestSaved => before.interestAhead - after.interestAhead;
  int get net => interestSaved - charges;
  bool get worthIt => !after.neverEnds && net > 0;

  int _emi(LoanSchedule s) =>
      s.rows.firstWhere((r) => r.due.isAfter(_now), orElse: () => s.rows.last).emi;
  int get emiBefore => _emi(before);
  int get emiAfter => _emi(after);

  int savedBy(DateTime d) => interestUntil(before, d) - interestUntil(after, d);

  /// Months until the interest saved has paid for the charges. Null when it
  /// never does.
  int? get monthsToRecover {
    if (!worthIt) return null;
    if (charges == 0) return 0;
    final first = before.next!.due;
    for (var i = 0; i < before.rows.length; i++) {
      if (savedBy(addMonths(first, i)) >= charges) return i + 1;
    }
    return null;
  }
}
