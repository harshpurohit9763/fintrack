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
import '../domain/form_draft.dart';
import '../domain/loan_engine.dart';
import 'finance_store.dart';
import 'form_errors.dart';
import 'prepay_controller.dart';

/// Changes made to an existing loan.
class LoanController extends GetxController {
  LoanController(this.store);
  final FinanceStore store;

  Future<void> markPaid(int loanId, int number, {DateTime? on, int? amount}) async {
    await store.repo.setPayment(loanId, number, paidOn: on, amount: amount);
    AppOverlay.toast(AppStrings.markedPaid);
  }

  Future<void> undoPaid(int loanId, int number) => store.repo.clearPayment(loanId, number);

  Future<bool> delete(LoanView v) async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deleteLoan,
        body: AppStrings.deleteLoanBody(v.loan.name),
        action: AppStrings.delete,
        danger: true);
    if (ok) await store.repo.deleteLoan(v.loan.id);
    return ok;
  }

  /// Records a repeating prepayment, or skips it when [record] is false.
  /// Returns false if the user backed out.
  Future<bool> settlePrepay(LoanView v, RepeatPrepay p,
      {required bool record, int? amount, DateTime? date}) async {
    final paid = amount ?? v.prepayAmount(p), on = date ?? p.nextDate;
    if (record) {
      final same = v.events.firstWhereOrNull((e) =>
          e.type == LoanEventType.prepayment &&
          e.amount == paid &&
          daysBetween(e.date, on).abs() <= AppConstants.duplicateWindowDays);
      if (same != null &&
          !await AppOverlay.confirm(
              title: AppStrings.duplicateTitle,
              body: AppStrings.duplicateBill(Fmt.exact(paid), Fmt.dayShort(same.date)),
              action: AppStrings.addAnyway)) {
        return false;
      }
    }
    final done = await store.repo.settleRepeatPrepay(
        p, FinanceStore.prepayRule(p).after(p.nextDate),
        amount: record ? paid : null, date: on);
    if (record && done) AppOverlay.toast(AppStrings.prepayAdded);
    return true;
  }

  Future<bool> stopPrepay(RepeatPrepay p) async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.stopPlan,
        body: AppStrings.stopPlanBody,
        action: AppStrings.stop,
        danger: true);
    if (ok) await store.repo.deleteRepeatPrepay(p.id);
    return ok;
  }

  Future<void> deleteEvent(LoanEvent e) async {
    if (await AppOverlay.confirm(
        title: AppStrings.deleteEvent,
        body: AppStrings.deleteEventBody,
        action: AppStrings.delete,
        danger: true)) {
      await store.repo.deleteEvent(e.id);
    }
  }
}

/// What the loan would look like after a change, for side-by-side choices.
class EffectPreview {
  const EffectPreview(this.emi, this.payoff, this.count, this.interest);
  final int emi;
  final DateTime? payoff;
  final int count;
  final int interest;
}

/// ROI change, prepayment and balance correction share one form.
class LoanEventForm extends GetxController with FormErrors {
  LoanEventForm(this.store, this.view, this.type, {this.initial, this.initialEffect, this.initialRate, this.on});
  final FinanceStore store;
  final LoanView view;
  final LoanEventType type;

  /// Amount and choice carried over from the planner.
  final int? initial;
  final EmiEffect? initialEffect;

  /// Said in chat.
  final double? initialRate;
  final DateTime? on;

  final value = TextEditingController();
  final emi = TextEditingController();
  final date = Rxn<DateTime>();
  final effect = Rxn<EmiEffect>();
  final previews = <EmiEffect, EffectPreview>{}.obs;

  DateTime get firstDate => view.loan.startDate;

  /// Rate changes can be entered ahead of time; money movements cannot.
  DateTime get lastDate =>
      type == LoanEventType.rateChange ? addMonths(store.now, 12) : store.now;
  bool get isRate => type == LoanEventType.rateChange;

  List<EmiEffect> get effects => switch (type) {
        LoanEventType.rateChange => EmiEffect.values,
        LoanEventType.prepayment => [EmiEffect.changeTenure, EmiEffect.changeEmi],
        LoanEventType.correction => [],
      };

  @override
  void onInit() {
    super.onInit();
    watchFields(
        text: {'value': value, 'emi': emi}, choices: {'date': date, 'effect': effect});
    if (initial == null && initialRate == null && on == null) return;
    value.text = initialRate == null ? Fmt.input(initial) : Fmt.number(initialRate!);
    effect.value = initialEffect;
    final d = on ?? store.now;
    setDate(d.isBefore(firstDate) || d.isAfter(lastDate) ? store.now : d);
  }

  @override
  void onClose() {
    value.dispose();
    emi.dispose();
    super.onClose();
  }

  LoanEventInput? _input(EmiEffect e) {
    final d = date.value;
    if (d == null) return null;
    if (isRate) {
      final r = Fmt.parseRate(value.text);
      if (r == null || r > AppConstants.maxRate) return null;
      final custom = Fmt.parseMoney(emi.text);
      if (e == EmiEffect.customEmi && (custom == null || custom == 0)) return null;
      return LoanEventInput(type: type, date: d, rate: r, effect: e, newEmi: custom);
    }
    final a = Fmt.parseMoney(value.text);
    if (a == null || a == 0) return null;
    return LoanEventInput(type: type, date: d, amount: a, effect: e);
  }

  void changed() {
    previews.clear();
    for (final e in effects) {
      final i = _input(e);
      if (i == null) continue;
      final s = LoanEngine.build(view.terms.withEvent(i), store.now);
      final after = s.rows.firstWhereOrNull((r) => r.due.isAfter(i.date));
      if (after == null) continue;
      previews[e] = EffectPreview(after.emi, s.payoff, s.rows.length, s.interestAhead);
    }
  }

  void setDate(DateTime d) {
    date.value = d;
    changed();
  }

  Future<bool> save() async {
    errors.clear();
    final d = date.value;
    if (d == null) errors['date'] = AppStrings.errDate;
    if (isRate) {
      final r = Fmt.parseRate(value.text);
      if (r == null || r > AppConstants.maxRate) errors['value'] = AppStrings.errRate;
      if (d != null &&
          view.events.any((e) => e.type == LoanEventType.rateChange && e.date == d)) {
        errors['date'] = AppStrings.errRateSameDay;
      }
    } else {
      final a = Fmt.parseMoney(value.text);
      if (a == null || a == 0 && type == LoanEventType.prepayment) {
        errors['value'] = AppStrings.errAmount;
      } else if (type == LoanEventType.prepayment && a > view.schedule.outstanding) {
        errors['value'] = AppStrings.errTooMuch(Fmt.money(view.schedule.outstanding));
      }
    }
    if (effects.isNotEmpty && effect.value == null) errors['effect'] = AppStrings.errEffect;
    if (effect.value == EmiEffect.customEmi && (Fmt.parseMoney(emi.text) ?? 0) == 0) {
      errors['emi'] = AppStrings.errEmi;
    }
    if (errors.isNotEmpty) return false;
    await store.repo.addEvent(LoanEventsCompanion.insert(
      loanId: view.loan.id,
      type: type,
      date: d!,
      effect: effect.value ?? EmiEffect.changeTenure,
      rate: Value(isRate ? Fmt.parseRate(value.text)! : 0),
      amount: Value(isRate ? 0 : Fmt.parseMoney(value.text)!),
      newEmi: Value(effect.value == EmiEffect.customEmi ? Fmt.parseMoney(emi.text) : null),
    ));
    AppOverlay.toast(AppStrings.loanUpdated);
    return true;
  }
}

enum PastEmis { allPaid, markMyself }

class LoanForm extends GetxController with FormErrors {
  LoanForm(this.store, [this.editing, this.draft]);
  final FinanceStore store;
  final LoanView? editing;

  /// What was said in chat.
  final FormDraft? draft;

  final name = TextEditingController();
  final lender = TextEditingController();
  final amount = TextEditingController();
  final rate = TextEditingController();
  final tenure = TextEditingController();
  final emi = TextEditingController();

  final category = Rxn<LoanCategory>();
  final method = InterestMethod.reducing.obs;
  final rest = InterestRest.monthly.obs;
  final start = Rxn<DateTime>();
  final firstEmi = Rxn<DateTime>();
  final parent = Rxn<LoanView>();
  final customEmi = false.obs;
  final past = Rxn<PastEmis>();
  final reminders = <int>{...AppConstants.defaultReminderDays}.obs;
  final calculatedEmi = RxnInt();
  final endDate = Rxn<DateTime>();
  final pastCount = 0.obs;
  final saving = false.obs;

  /// A repeating prepayment to start a new loan with.
  final payExtra = false.obs;
  late final extra = RepeatPrepayForm(store, typedTerms: _typedTerms);

  @override
  void onInit() {
    super.onInit();
    watchFields(
      text: {'lender': lender, 'amount': amount, 'rate': rate, 'tenure': tenure, 'emi': emi},
      choices: {
        'category': category,
        'start': start,
        'firstEmi': firstEmi,
        'emi': customEmi,
        'past': past,
      },
    );
    extra.onInit();
    final l = editing?.loan;
    if (l == null) return _fromDraft();
    name.text = l.name;
    lender.text = l.lender;
    amount.text = Fmt.input(l.principal);
    rate.text = Fmt.number(l.rate);
    tenure.text = '${l.tenure}';
    category.value = l.category;
    method.value = l.method;
    rest.value = l.rest;
    start.value = l.startDate;
    firstEmi.value = l.firstEmi;
    parent.value = l.parentId == null ? null : store.loan(l.parentId!);
    customEmi.value = l.emiOverride != null;
    emi.text = Fmt.input(l.emiOverride);
    reminders
      ..clear()
      ..addAll(editing!.reminderDays);
    changed();
  }

  @override
  void onClose() {
    extra.onClose();
    for (final c in [name, lender, amount, rate, tenure, emi]) {
      c.dispose();
    }
    super.onClose();
  }

  void changed() {
    final p = Fmt.parseMoney(amount.text), r = Fmt.parseRate(rate.text);
    final n = int.tryParse(tenure.text), f = firstEmi.value;
    final okTenure = n != null && n > 0 && n <= AppConstants.maxTenureMonths;
    calculatedEmi.value =
        p != null && p > 0 && r != null && r <= AppConstants.maxRate && okTenure
            ? LoanEngine.emiFor(p, r, n, method: method.value)
            : null;
    endDate.value = okTenure && f != null ? addMonths(f, n - 1) : null;
    var c = 0;
    if (f != null && okTenure) {
      while (c < n && addMonths(f, c, anchorDay: f.day).isBefore(store.now)) {
        c++;
      }
    }
    pastCount.value = c;
    if (editing == null) extra.changed();
  }

  /// EMIs so far are taken as paid, so the outcome is about what comes next.
  LoanTerms? _typedTerms() {
    final p = Fmt.parseMoney(amount.text), r = Fmt.parseRate(rate.text);
    final s = start.value, f = firstEmi.value;
    final own = customEmi.value ? Fmt.parseMoney(emi.text) : null;
    if (calculatedEmi.value == null || s == null || f == null || !f.isAfter(s)) return null;
    if (customEmi.value && (own == null || own == 0)) return null;
    return LoanTerms(
        principal: p!,
        rate: r!,
        start: s,
        firstEmi: f,
        tenure: int.parse(tenure.text),
        emiOverride: own,
        method: method.value,
        rest: rest.value,
        payments: {for (var i = 1; i <= pastCount.value; i++) i: const PaymentInput()});
  }

  void _fromDraft() {
    final d = draft;
    if (d == null) return;
    lender.text = d.party ?? '';
    amount.text = Fmt.input(d.amount);
    rate.text = d.rate == null ? '' : Fmt.number(d.rate!);
    tenure.text = '${d.months ?? ''}';
    category.value = LoanCategory.values.asNameMap()[d.sub];
    if (d.flat) method.value = InterestMethod.flat;
    start.value = d.date;
    firstEmi.value = d.next ?? (d.date == null ? null : addMonths(d.date!, 1));
    changed();
    // Rupee rounding differs between banks, so only a real gap is kept.
    final typed = d.emi, own = calculatedEmi.value;
    if (typed != null && (own == null || (typed - own).abs() > AppConstants.emiRounding)) {
      customEmi.value = true;
      emi.text = Fmt.input(typed);
      changed();
    }
  }

  void setStart(DateTime d) {
    start.value = d;
    firstEmi.value ??= addMonths(d, 1);
    changed();
  }

  void setFirstEmi(DateTime d) {
    firstEmi.value = d;
    changed();
  }

  void setEnd(DateTime d) {
    final f = firstEmi.value;
    if (f == null) return;
    tenure.text = '${monthsBetween(f, d) + 1}';
    changed();
  }

  void toggleReminder(int d) => reminders.contains(d) ? reminders.remove(d) : reminders.add(d);

  /// Loans a top-up can sit on.
  List<LoanView> get parents => store.loans
      .where((l) => l.loan.category == LoanCategory.home && l.loan.id != editing?.loan.id)
      .toList();

  bool _validate() {
    errors.clear();
    final p = Fmt.parseMoney(amount.text), r = Fmt.parseRate(rate.text);
    final n = int.tryParse(tenure.text);
    if (category.value == null) errors['category'] = AppStrings.errCategory;
    if (lender.text.trim().isEmpty) errors['lender'] = AppStrings.errLender;
    if (p == null || p == 0) errors['amount'] = AppStrings.errAmount;
    if (r == null || r > AppConstants.maxRate) errors['rate'] = AppStrings.errRate;
    if (n == null || n == 0 || n > AppConstants.maxTenureMonths) {
      errors['tenure'] = AppStrings.errTenure;
    }
    if (start.value == null) errors['start'] = AppStrings.errDate;
    if (firstEmi.value == null) {
      errors['firstEmi'] = AppStrings.errDate;
    } else if (start.value != null && !firstEmi.value!.isAfter(start.value!)) {
      errors['firstEmi'] = AppStrings.errFirstEmi;
    }
    if (customEmi.value && errors.isEmpty) {
      final e = Fmt.parseMoney(emi.text) ?? 0;
      final interest = p! * r! / 1200;
      if (e == 0) {
        errors['emi'] = AppStrings.errEmi;
      } else if (e <= interest) {
        errors['emi'] = AppStrings.errEmiLow(Fmt.money(interest.ceil()));
      }
    }
    if (editing == null && pastCount.value > 0 && past.value == null) {
      errors['past'] = AppStrings.errPast;
    }
    final extraOk = editing != null || !payExtra.value || extra.validate();
    return errors.isEmpty && extraOk;
  }

  Future<bool> save() async {
    if (saving.value) return false;
    if (!_validate()) {
      AppOverlay.toast(AppStrings.errFix, tone: ToastTone.bad);
      return false;
    }
    saving.value = true;
    try {
      final label = name.text.trim();
      final cat = category.value!;
      await store.repo.saveLoan(
        LoansCompanion(
          id: editing == null ? const Value.absent() : Value(editing!.loan.id),
          name: Value(label.isEmpty ? AppStrings.loanCategory(cat) : label),
          lender: Value(lender.text.trim()),
          category: Value(cat),
          method: Value(method.value),
          rest: Value(rest.value),
          principal: Value(Fmt.parseMoney(amount.text)!),
          rate: Value(Fmt.parseRate(rate.text)!),
          startDate: Value(start.value!),
          firstEmi: Value(firstEmi.value!),
          tenure: Value(int.parse(tenure.text)),
          emiOverride: Value(customEmi.value ? Fmt.parseMoney(emi.text) : null),
          parentId: Value(cat == LoanCategory.topUp ? parent.value?.loan.id : null),
          reminderDays: Value(FinanceStore.joinDays(reminders)),
        ),
        paidThrough: past.value == PastEmis.allPaid ? pastCount.value : 0,
        prepay: editing == null && payExtra.value ? extra.row : null,
      );
      AppOverlay.toast(editing == null ? AppStrings.loanAdded : AppStrings.loanUpdated);
      return true;
    } finally {
      saving.value = false;
    }
  }
}
