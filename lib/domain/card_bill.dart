import 'dart:math' as math;

import '../core/utils/dates.dart';

/// What a credit card needs, worked out from purchases and bill payments.
class CardBill {
  const CardBill({
    required this.owed,
    required this.toPay,
    required this.statementOn,
    required this.dueOn,
  });

  /// Everything unpaid today. Negative when the card is overpaid.
  final int owed;

  /// Left to pay from the last statement.
  final int toPay;
  final DateTime statementOn;

  /// When [toPay] is due.
  final DateTime dueOn;

  /// Bought since the last statement.
  int get unbilled => owed - toPay;
}

DateTime dueAfter(DateTime statement, int dueDay) {
  final d = addMonths(statement.monthStart, 0, anchorDay: dueDay);
  return d.isAfter(statement) ? d : addMonths(statement.monthStart, 1, anchorDay: dueDay);
}

/// [opening] was owed on [openedOn] and is due on the first due date from then.
/// Purchases dated earlier are already inside it.
CardBill cardBill({
  required int opening,
  required DateTime openedOn,
  required int statementDay,
  required int dueDay,
  required Iterable<(DateTime, int)> purchases,
  required Iterable<(DateTime, int)> payments,
  required DateTime now,
}) {
  var statement = addMonths(now.monthStart, 0, anchorDay: statementDay);
  if (statement.isAfter(now)) {
    statement = addMonths(now.monthStart, -1, anchorDay: statementDay);
  }
  // Added after this bill's due date: whether that bill was paid is unknown,
  // so the opening amount waits for the next one instead of showing as late.
  final dueOn = dueAfter(statement, dueDay);
  var owed = opening, billed = openedOn.isAfter(dueOn) ? 0 : opening;
  for (final (date, amount) in purchases) {
    if (date.isBefore(openedOn)) continue;
    owed += amount;
    if (!date.isAfter(statement)) billed += amount;
  }
  final paid = payments.fold(0, (s, p) => s + p.$2);
  return CardBill(
    owed: owed - paid,
    toPay: math.max(0, billed - paid),
    statementOn: statement,
    dueOn: dueOn,
  );
}
