import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';
import '../domain/loan_engine.dart';
import '../domain/prepay_rule.dart';
import 'finance_store.dart';

class PrepayPlan {
  const PrepayPlan({
    required this.view,
    required this.amount,
    required this.saved,
    required this.months,
    required this.emi,
    required this.payoff,
    this.extra,
  });
  final LoanView view;

  /// What is used on this loan: never more than is pending.
  final int amount;

  /// Interest saved. Null when the loan never ends as it is, or after this.
  final int? saved;
  final int months;
  final int? emi;
  final DateTime? payoff;

  /// Paid in all, for a repeating prepayment only.
  final int? extra;
  bool get closes => extra == null && amount >= view.schedule.outstanding;
}

/// Tries a prepayment on every loan. Nothing here is stored.
class PlannerController extends GetxController {
  PlannerController(this.store);
  final FinanceStore store;

  final amount = AppConstants.plannerStart.obs;
  final effect = EmiEffect.changeTenure.obs;
  final repeating = false.obs;
  final every = 1.obs;
  late final text = TextEditingController(text: Fmt.input(amount.value));

  int get most => store.activeLoans.fold(
      AppConstants.plannerStep, (m, l) => l.schedule.outstanding > m ? l.schedule.outstanding : m);

  @override
  void onInit() {
    super.onInit();
    if (amount.value > most) slide(most.toDouble());
  }

  @override
  void onClose() {
    text.dispose();
    super.onClose();
  }

  /// The slider covers everyday amounts. More can be typed.
  int get slideMost => repeating.value ? math.min(most, AppConstants.repeatMost) : most;

  void setRepeating(bool on) {
    repeating.value = on;
    slide((on ? AppConstants.repeatStart : AppConstants.plannerStart).toDouble());
  }

  void slide(double v) {
    final step = repeating.value ? AppConstants.repeatStep : AppConstants.plannerStep;
    amount.value =
        v >= slideMost ? slideMost : ((v / step).round() * step).clamp(0, slideMost);
    text.text = Fmt.input(amount.value);
  }

  void typed(String s) => amount.value = (Fmt.parseMoney(s) ?? 0).clamp(0, most);

  static PrepayPlan plan(LoanView v, int amount, EmiEffect effect, DateTime now) {
    final before = v.schedule;
    final used = amount > before.outstanding ? before.outstanding : amount;
    if (used >= before.outstanding) {
      return PrepayPlan(
          view: v,
          amount: used,
          saved: before.neverEnds ? null : before.interestAhead,
          months: before.remainingCount,
          emi: null,
          payoff: now);
    }
    final after = LoanEngine.build(
        v.terms.withEvent(LoanEventInput(
            type: LoanEventType.prepayment, date: now, amount: used, effect: effect)),
        now);
    return PrepayPlan(
      view: v,
      amount: used,
      saved: before.neverEnds || after.neverEnds
          ? null
          : before.interestAhead - after.interestAhead,
      months: before.neverEnds || after.neverEnds ? 0 : before.rows.length - after.rows.length,
      emi: after.rows.firstWhereOrNull((r) => r.due.isAfter(now))?.emi,
      payoff: after.payoff,
    );
  }

  static PrepayPlan repeat(
      LoanView v, int amount, int every, EmiEffect effect, DateTime now) {
    final next = v.schedule.next?.due ?? now;
    final used = math.min(amount, v.schedule.outstanding);
    final f = PrepayForecast.of(
        v.terms,
        [
          PrepayRule(
              amount: used, start: next, next: next, day: next.day, every: every, effect: effect)
        ],
        now,
        others: v.openPrepays.map(FinanceStore.prepayRule).toList());
    return PrepayPlan(
        view: v,
        amount: used,
        saved: f.saved,
        months: f.months,
        emi: null,
        payoff: f.ends,
        extra: f.extra);
  }

  /// Best first.
  List<PrepayPlan> get plans => amount.value == 0
      ? []
      : [
          for (final l in store.activeLoans)
            repeating.value
                ? repeat(l, amount.value, every.value, effect.value, store.now)
                : plan(l, amount.value, effect.value, store.now)
        ]
    ..sort((a, b) => (b.saved ?? -1).compareTo(a.saved ?? -1));
}
