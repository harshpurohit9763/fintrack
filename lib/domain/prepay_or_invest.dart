import 'dart:math' as math;

import 'enums.dart';
import 'loan_engine.dart';

/// The same money, put into the loan or invested. Both ways pay out the same
/// amount every month until the loan would have ended by itself, and both end
/// without the loan, so what is left over can be compared.
class PrepayOrInvest {
  PrepayOrInvest._(this.before, this.after, this._prepay, this._invest, this.monthsEarlier,
      this.interestSaved, this.extra);
  final LoanSchedule before, after;

  /// What each way can invest, by month from now.
  final List<int> _prepay, _invest;
  final int monthsEarlier, interestSaved;

  /// Paid extra in all when prepaying.
  final int extra;

  /// [amount] is paid once now, or with every EMI when [monthly].
  factory PrepayOrInvest.of(LoanTerms t, LoanSchedule before, DateTime now,
      {required int amount, required bool monthly}) {
    bool open(Instalment r) =>
        r.status == EmiStatus.pending || r.status == EmiStatus.upcoming;
    final old = before.rows.where(open).toList();
    final dates = monthly ? [for (final r in old) r.due] : [now];
    final after = LoanEngine.build(
        t.withEvents([
          for (final d in dates)
            LoanEventInput(type: LoanEventType.prepayment, date: d, amount: amount)
        ]),
        now);
    final fresh = after.rows.where(open).toList();
    // The last extra payment is only as large as what was left to repay.
    var used = before.outstanding - fresh.fold<int>(0, (s, r) => s + r.emi - r.interest);
    int take() {
      final x = math.min(math.max(used, 0), amount);
      used -= x;
      return x;
    }

    final n = old.length;
    final prepay = List.filled(n + 1, 0), invest = List.filled(n + 1, 0);
    var extra = 0;
    if (!monthly) {
      final x = take();
      extra += x;
      prepay[0] = amount - x;
      invest[0] = amount;
    }
    for (var i = 0; i < n; i++) {
      final paid = i < fresh.length ? fresh[i].emi : 0;
      final x = monthly ? take() : 0;
      extra += x;
      prepay[i + 1] = old[i].emi - paid + (monthly ? amount - x : 0);
      invest[i + 1] = monthly ? amount : 0;
    }
    return PrepayOrInvest._(before, after, prepay, invest, n - fresh.length,
        before.interestAhead - after.interestAhead, extra);
  }

  /// Worth of [flows] at the end, with [yearly] percent return and [tax]
  /// percent taken from the gain.
  static int _worth(List<int> flows, double yearly, double tax) {
    final step = math.pow(1 + yearly / 100, 1 / 12);
    var value = 0.0;
    var put = 0;
    for (final f in flows) {
      value = value * step + f;
      put += f;
    }
    final gain = value - put;
    return (value - math.max(0, gain) * tax / 100).round();
  }

  int ifPrepaid(double yearly, double tax) => _worth(_prepay, yearly, tax);
  int ifInvested(double yearly, double tax) => _worth(_invest, yearly, tax);

  /// The return at which both come out the same. Null when even [most] is
  /// not enough.
  double? breakEven(double tax, {double most = 60}) {
    bool wins(double r) => ifInvested(r, tax) > ifPrepaid(r, tax);
    if (!wins(most)) return null;
    var low = 0.0, high = most;
    for (var i = 0; i < 40; i++) {
      final mid = (low + high) / 2;
      wins(mid) ? high = mid : low = mid;
    }
    return high;
  }
}
