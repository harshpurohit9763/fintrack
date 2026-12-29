import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/loan_engine.dart';
import '../domain/prepay_rule.dart';
import 'finance_store.dart';
import 'form_errors.dart';

/// A repeating prepayment, on a loan that exists or on one being typed in.
class RepeatPrepayForm extends GetxController with FormErrors {
  RepeatPrepayForm(this.store,
      {this.view, this.editing, this.typedTerms, int? initial, int? every, EmiEffect? effect})
      : every = (editing?.everyMonths ?? every ?? 1).obs,
        effect = (editing?.effect ?? effect ?? EmiEffect.changeTenure).obs,
        amount = TextEditingController(
            text: Fmt.input(editing == null
                ? initial
                : FinanceStore.prepayRule(editing).amountOn(editing.nextDate))),
        stepUp = TextEditingController(
            text: editing == null || editing.stepUp == 0 ? '' : Fmt.number(editing.stepUp)),
        next = Rxn(editing?.nextDate),
        ends = Rxn(editing?.endsOn),
        untilLoanEnds = (editing?.endsOn == null).obs,
        reminders = <int>{
          ...FinanceStore.parseDays(editing?.reminderDays ?? AppConstants.defaultBillReminders)
        }.obs;

  final FinanceStore store;
  final LoanView? view;
  final RepeatPrepay? editing;

  /// Terms of a loan that is not saved yet. Null until they are complete.
  final LoanTerms? Function()? typedTerms;

  final TextEditingController amount, stepUp;
  final RxInt every;
  final Rx<EmiEffect> effect;
  final Rxn<DateTime> next, ends;
  final RxBool untilLoanEnds;
  final RxSet<int> reminders;
  final forecast = Rxn<PrepayForecast>();
  late final _opened = amount.text;
  bool _dateChosen = false;

  LoanTerms? get _terms => view?.terms ?? typedTerms?.call();

  @override
  void onInit() {
    super.onInit();
    _opened;
    watchFields(
        text: {'amount': amount, 'stepUp': stepUp},
        choices: {'next': next, 'ends': ends});
    ever(untilLoanEnds, (_) => errors.remove('ends'));
    changed();
  }

  @override
  void onClose() {
    amount.dispose();
    stepUp.dispose();
    super.onClose();
  }

  DateTime get firstDate {
    final start = _terms?.start ?? store.now, now = store.now;
    final open = editing?.nextDate;
    if (open != null && open.isBefore(now)) return open;
    return start.isAfter(now) ? start : now;
  }

  DateTime get lastDate {
    final far = addMonths(firstDate, AppConstants.maxTenureMonths);
    return forecast.value?.before.payoff ?? view?.schedule.payoff ?? far;
  }

  List<RepeatPrepay> get _others => [
        for (final p in view?.openPrepays ?? const <RepeatPrepay>[])
          if (p.id != editing?.id) p
      ];
  bool get onTopOfOthers => _others.isNotEmpty;

  double? get _step =>
      stepUp.text.trim().isEmpty ? 0 : Fmt.parseRate(stepUp.text);

  PrepayRule? get _rule {
    final a = Fmt.parseMoney(amount.text), d = next.value, s = _step;
    if (a == null || a == 0 || d == null) return null;
    if (s == null || s < 0 || s > AppConstants.maxStepUp) return null;
    if (!untilLoanEnds.value && ends.value == null) return null;
    final e = editing;
    // The yearly increase keeps counting from where it did unless the amount
    // or the increase itself is changed.
    final same = e != null && amount.text == _opened && s == e.stepUp;
    return PrepayRule(
        amount: same ? e.amount : a,
        start: same ? e.startedOn : d,
        next: d,
        day: e != null && d == e.nextDate ? e.day : d.day,
        every: every.value,
        ends: untilLoanEnds.value ? null : ends.value,
        stepUp: s,
        effect: effect.value);
  }

  /// Works the outcome out again after any change.
  void changed() {
    final t = _terms;
    if (editing == null && !_dateChosen) {
      next.value = view != null
          ? view!.schedule.next?.due ?? store.now
          : t == null
              ? null
              : _firstDue(t);
    }
    final r = _rule;
    forecast.value = t == null || r == null
        ? null
        : PrepayForecast.of(t, [r], store.now,
            others: _others.map(FinanceStore.prepayRule).toList());
  }

  DateTime _firstDue(LoanTerms t) {
    for (var i = 0;; i++) {
      final d = addMonths(t.firstEmi, i, anchorDay: t.firstEmi.day);
      if (!d.isBefore(store.now)) return d;
    }
  }

  void setNext(DateTime d) {
    _dateChosen = true;
    next.value = d;
    changed();
  }

  void toggleReminder(int d) => reminders.contains(d) ? reminders.remove(d) : reminders.add(d);

  bool validate() {
    errors.clear();
    final a = Fmt.parseMoney(amount.text), s = _step, d = next.value;
    final owed = view?.schedule.outstanding ?? _terms?.principal;
    if (a == null || a == 0) {
      errors['amount'] = AppStrings.errAmount;
    } else if (owed != null && a > owed) {
      errors['amount'] = AppStrings.errTooMuch(Fmt.money(owed));
    }
    if (s == null || s < 0 || s > AppConstants.maxStepUp) {
      errors['stepUp'] = AppStrings.errStepUp(Fmt.rate(AppConstants.maxStepUp));
    }
    if (d == null) {
      errors['next'] = AppStrings.errDate;
    } else if (d.isAfter(lastDate)) {
      errors['next'] = AppStrings.errAfterLoan;
    }
    if (!untilLoanEnds.value) {
      if (ends.value == null) {
        errors['ends'] = AppStrings.errDate;
      } else if (d != null && ends.value!.isBefore(d)) {
        errors['ends'] = AppStrings.errEndsEarly;
      }
    }
    return errors.isEmpty;
  }

  RepeatPrepaysCompanion row(int loanId) {
    final r = _rule!;
    return RepeatPrepaysCompanion(
      id: editing == null ? const Value.absent() : Value(editing!.id),
      loanId: Value(loanId),
      amount: Value(r.amount),
      startedOn: Value(r.start),
      nextDate: Value(r.next),
      day: Value(r.day),
      everyMonths: Value(r.every),
      endsOn: Value(r.ends),
      stepUp: Value(r.stepUp),
      effect: Value(r.effect),
      reminderDays: Value(FinanceStore.joinDays(reminders)),
    );
  }

  Future<bool> save() async {
    if (!validate()) return false;
    await store.repo.saveRepeatPrepay(row(view!.loan.id));
    AppOverlay.toast(AppStrings.repeatPrepaySaved);
    return true;
  }
}
