/// All domain dates are UTC midnights, so day differences are exact and
/// time zones can never shift a due date.
DateTime dateOf(int y, int m, int d) => DateTime.utc(y, m, d);

DateTime today() => DateTime.now().asDate;

int daysBetween(DateTime a, DateTime b) => b.difference(a).inDays;

int daysInMonth(int y, int m) => DateTime.utc(y, m + 1, 0).day;

/// Adds months keeping [anchorDay] where the month allows it (31 Jan -> 28 Feb -> 31 Mar).
DateTime addMonths(DateTime d, int months, {int? anchorDay}) {
  final first = DateTime.utc(d.year, d.month + months, 1);
  final day = anchorDay ?? d.day;
  final last = daysInMonth(first.year, first.month);
  return DateTime.utc(first.year, first.month, day > last ? last : day);
}

int monthsBetween(DateTime a, DateTime b) =>
    (b.year - a.year) * 12 + b.month - a.month;

extension DateX on DateTime {
  DateTime get asDate => DateTime.utc(year, month, day);
  DateTime get monthStart => DateTime.utc(year, month, 1);
  DateTime get monthEnd => DateTime.utc(year, month + 1, 0);
  bool sameMonth(DateTime o) => year == o.year && month == o.month;
}
