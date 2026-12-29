import 'dart:math' as math;

import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';

/// Everything the home-screen widget shows, as text. It works nothing out
/// itself, so it can never disagree with the app.
Map<String, String> widgetSummary(FinanceStore store, String theme) {
  final m = store.summary(store.now), free = store.guiltFree;
  final whole = math.max(m.income, m.out);
  String part(int v) => '${v * 1000 ~/ whole}';
  final due = <(DateTime, String, String)>[
    if (store.dues.firstOrNull case (final l, final r)?) (r.due, l.loan.name, Fmt.money(r.emi)),
    for (final c in store.cardsDue.take(1)) (c.bill.dueOn, c.card.name, Fmt.money(c.bill.toPay)),
    for (final l in store.loans)
      for (final p in l.openPrepays)
        (p.nextDate, AppStrings.extraFor(l.loan.name), Fmt.money(l.prepayAmount(p))),
    for (final r in store.recurrings.where((r) => r.kind == EntryKind.expense))
      (
        r.nextDate,
        store.billName(r),
        r.varies ? AppStrings.about(Fmt.money(store.estimate(r))) : Fmt.money(r.amount)
      ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  final next = due.firstOrNull;
  final (label, amount, tone, sub) = free != null
      ? (
          free.amount < 0 ? AppStrings.overBy : AppStrings.guiltFree,
          free.amount,
          free.amount < 0 ? 'over' : 'good',
          free.amount > 0 ? AppStrings.perDay(Fmt.money(free.perDay), free.days) : ''
        )
      : m.income == 0
          ? (AppStrings.goneOut, m.out, 'plain', AppStrings.insNoIncome)
          : (
              m.saved < 0 ? AppStrings.short : AppStrings.left,
              m.saved,
              m.saved < 0 ? 'over' : 'plain',
              AppStrings.incomeOf(Fmt.money(m.income))
            );
  return {
    'theme': theme,
    'day': Fmt.iso(store.now),
    'label': label,
    'amount': Fmt.money(amount.abs()),
    'tone': tone,
    'sub': sub,
    'subLasts': free == null ? '1' : '0',
    'emi': Fmt.money(m.emi),
    'spent': Fmt.money(m.spend),
    'left': Fmt.money(math.max(0, m.saved)),
    'emiLabel': AppStrings.emi,
    'spentLabel': AppStrings.spent,
    'leftLabel': AppStrings.savedLabel,
    'old': AppStrings.widgetOld,
    if (whole > 0) 'emiPart': part(m.emi),
    if (whole > 0) 'outPart': part(m.out),
    if (next != null)
      'dueTitle': next.$1.isBefore(store.now)
          ? AppStrings.widgetLate(next.$2, Fmt.dayShort(next.$1))
          : AppStrings.widgetDue(next.$2, Fmt.dayShort(next.$1)),
    if (next != null) 'dueAmount': next.$3,
  };
}
