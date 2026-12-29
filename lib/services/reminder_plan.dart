import 'dart:math' as math;

import '../controllers/finance_store.dart';
import '../controllers/prefs.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../domain/card_bill.dart';
import '../domain/enums.dart';

enum ReminderKind { emi, bill, card, iou, income, prepay, paper, backup }

/// What a reminder is about. Travels with the notification as text.
class ReminderTarget {
  const ReminderTarget(this.kind, this.id, [this.number, this.due]);
  final ReminderKind kind;
  final int id;

  /// EMI number and due date, for EMIs only.
  final int? number;
  final DateTime? due;

  String get text =>
      [kind.name, id, ?number, if (due != null) Fmt.iso(due!)].join(':');

  static ReminderTarget? parse(String? s) {
    final p = (s ?? '').split(':');
    // Version 1 sent only the loan id.
    if (p.length == 1) {
      final id = int.tryParse(p[0]);
      return id == null ? null : ReminderTarget(ReminderKind.emi, id);
    }
    final kind = ReminderKind.values.where((k) => k.name == p[0]).firstOrNull;
    final id = int.tryParse(p[1]);
    if (kind == null || id == null) return null;
    return ReminderTarget(kind, id, p.length > 2 ? int.tryParse(p[2]) : null,
        p.length > 3 ? DateTime.tryParse(p[3])?.asDate : null);
  }
}

class Reminder {
  const Reminder(this.at, this.title, this.body, this.target);
  final DateTime at;
  final String title;
  final String body;
  final ReminderTarget target;
}

/// Works out reminders from the records. Pure, so it can be tested.
List<Reminder> planReminders(FinanceStore store, DateTime now, int hour) {
  final out = <Reminder>[];
  void add(DateTime due, List<int> days, ReminderTarget target, String body,
      String Function(int) title) {
    for (final d in days) {
      final at = DateTime(due.year, due.month, due.day - d, hour);
      if (at.isAfter(now)) out.add(Reminder(at, title(d), body, target));
    }
  }

  for (final l in store.activeLoans) {
    final open = l.schedule.rows
        .where((r) => r.status == EmiStatus.pending || r.status == EmiStatus.upcoming)
        .take(AppConstants.reminderInstalmentsAhead);
    for (final r in open) {
      add(
          r.due,
          l.reminderDays,
          ReminderTarget(ReminderKind.emi, l.loan.id, r.number, r.due),
          AppStrings.reminderBody(Fmt.money(r.emi), Fmt.dayShort(r.due)),
          (d) => AppStrings.reminderTitle(l.loan.name, d));
    }
    for (final p in l.openPrepays) {
      final until = addMonths(p.nextDate, AppConstants.billMonthsAhead - 1);
      for (final (due, amount) in FinanceStore.prepayRule(p).payments(until: until)) {
        add(
            due,
            FinanceStore.parseDays(p.reminderDays),
            ReminderTarget(ReminderKind.prepay, l.loan.id),
            AppStrings.prepayReminderBody(
                Fmt.money(math.min(amount, l.schedule.outstanding))),
            (d) => AppStrings.prepayReminder(l.loan.name, d));
      }
    }
  }
  for (final r in store.recurrings) {
    final name = store.billName(r), amount = Fmt.money(store.estimate(r));
    for (var i = 0; i < AppConstants.billMonthsAhead; i += r.everyMonths) {
      add(
          addMonths(r.nextDate, i, anchorDay: r.day),
          FinanceStore.parseDays(r.reminderDays),
          ReminderTarget(ReminderKind.bill, r.id),
          AppStrings.billReminderBody(r.varies ? AppStrings.about(amount) : amount),
          (d) => AppStrings.billReminder(name, d));
    }
  }
  for (final c in store.cards) {
    final target = ReminderTarget(ReminderKind.card, c.card.id);
    String title(int d) => AppStrings.cardReminder(c.card.name, d);
    if (c.bill.toPay > 0) {
      add(c.bill.dueOn, c.reminderDays, target,
          AppStrings.cardReminderBody(Fmt.money(c.bill.toPay)), title);
    }
    if (c.bill.owed <= 0) continue;
    // The next bill is not made yet, so its amount is unknown.
    final next = addMonths(c.bill.statementOn, 1, anchorDay: c.card.statementDay);
    add(dueAfter(next, c.card.dueDay), c.reminderDays, target, AppStrings.cardReminderLater,
        title);
  }
  for (final i in store.ious) {
    final due = i.iou.dueOn;
    if (due == null || i.settled) continue;
    add(
        due,
        const [1, 0],
        ReminderTarget(ReminderKind.iou, i.iou.id),
        AppStrings.cardReminderBody(Fmt.money(i.left)),
        (d) => i.iou.kind == IouKind.lent
            ? AppStrings.lentReminder(i.iou.person, d)
            : AppStrings.borrowedReminder(i.iou.person, d));
  }
  for (final e in store.expected) {
    add(
        e.date,
        const [0],
        ReminderTarget(ReminderKind.income, e.id),
        AppStrings.incomeReminderBody(Fmt.money(e.amount)),
        (d) => AppStrings.incomeReminder(store.expectedName(e), d));
  }
  for (final p in store.papers) {
    final due = p.paper.expiresOn;
    if (due == null) continue;
    add(
        due,
        FinanceStore.parseDays(p.paper.reminderDays),
        ReminderTarget(ReminderKind.paper, p.paper.id),
        AppStrings.paperReminderBody(Fmt.day(due)),
        (d) => AppStrings.paperReminder(p.paper.name, d));
  }
  if (store.backupDue case var due?) {
    // Late already: once a week on the same weekday until it is made.
    while (!DateTime(due.year, due.month, due.day, hour).isAfter(now)) {
      due = due.add(const Duration(days: AppConstants.backupNagDays));
    }
    add(due, const [0], const ReminderTarget(ReminderKind.backup, 0),
        AppStrings.backupReminderBody, (_) => AppStrings.backupReminder);
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(AppConstants.maxScheduledReminders).toList();
}
