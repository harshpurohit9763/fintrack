import 'dart:math' as math;

/// The made-up figures of the welcome screens. The arithmetic is real.
abstract final class Sample {
  static const principal = 500000000, rate = 8.5, months = 240, extra = 500000;
  static const mostExtra = 2500000, extraStep = 100000;

  /// EMIs, bills, savings and other spending out of one month's income.
  static const income = 12000000;
  static const List<int> parts = [4339100, 820900, 2400000, 2600000];
  static final int left = income - parts.fold(0, (s, p) => s + p);

  static final plain = SampleLoan(0);
}

class SampleLoan {
  SampleLoan(int extra) {
    const r = Sample.rate / 1200;
    final grow = math.pow(1 + r, Sample.months);
    final emi = Sample.principal * r * grow / (grow - 1);
    var left = Sample.principal.toDouble(), paid = 0.0;
    while (left > 100 && balances.length <= Sample.months) {
      final i = left * r;
      paid += i;
      left = math.max(0, left + i - emi - extra);
      balances.add(left);
    }
    interest = paid.round();
  }

  /// Pending after each month, in paise.
  final balances = <double>[Sample.principal.toDouble()];
  late final int interest;
  int get months => balances.length - 1;
  int get saved => Sample.plain.interest - interest;
  int get sooner => Sample.plain.months - months;

  double at(double month) {
    final a = month.floor().clamp(0, months), b = math.min(a + 1, months);
    return balances[a] + (balances[b] - balances[a]) * (month - a);
  }
}
