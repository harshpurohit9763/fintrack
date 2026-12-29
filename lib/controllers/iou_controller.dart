import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'finance_store.dart';
import 'form_errors.dart';

class IouController extends GetxController {
  IouController(this.store);
  final FinanceStore store;

  Future<bool> pay(IouView v, int amount, DateTime date) async {
    await store.repo.addIouPayment(v.iou.id, amount, date);
    AppOverlay.toast(AppStrings.saved);
    return true;
  }

  Future<void> deletePayment(IouPayment p) async {
    if (await AppOverlay.confirm(
        title: AppStrings.deletePayment,
        body: AppStrings.deletePaymentBody,
        action: AppStrings.delete,
        danger: true)) {
      await store.repo.deleteIouPayment(p.id);
    }
  }

  Future<bool> delete(Iou i) async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deleteIou,
        body: AppStrings.deleteIouBody(i.person),
        action: AppStrings.delete,
        danger: true);
    if (ok) await store.repo.deleteIou(i.id);
    return ok;
  }
}

class IouForm extends GetxController with FormErrors {
  IouForm(this.store, [this.editing, this.draft]);
  final FormDraft? draft;
  final FinanceStore store;
  final IouView? editing;

  final person = TextEditingController();
  final amount = TextEditingController();
  final note = TextEditingController();
  final kind = IouKind.lent.obs;
  final date = Rxn<DateTime>();
  final dueOn = Rxn<DateTime>();

  @override
  void onInit() {
    super.onInit();
    watchFields(
        text: {'person': person, 'amount': amount}, choices: {'due': dueOn, 'date': date});
    final i = editing?.iou;
    date.value = i?.date ?? store.now;
    if (i == null) {
      final d = draft;
      if (d == null) return;
      kind.value = IouKind.values.asNameMap()[d.sub] ?? IouKind.lent;
      person.text = d.party ?? '';
      amount.text = Fmt.input(d.amount);
      note.text = d.name ?? '';
      if (d.date != null && !d.date!.isAfter(store.now)) date.value = d.date;
      dueOn.value = d.next;
      return;
    }
    kind.value = i.kind;
    person.text = i.person;
    amount.text = Fmt.input(i.amount);
    note.text = i.note;
    dueOn.value = i.dueOn;
  }

  @override
  void onClose() {
    for (final c in [person, amount, note]) {
      c.dispose();
    }
    super.onClose();
  }

  Future<bool> save() async {
    errors.clear();
    final a = Fmt.parseMoney(amount.text), v = editing;
    if (person.text.trim().isEmpty) errors['person'] = AppStrings.errName;
    if (a == null || a == 0) {
      errors['amount'] = AppStrings.errAmount;
    } else if (v != null && a < v.iou.amount - v.left) {
      errors['amount'] = AppStrings.errPaidMore(Fmt.exact(v.iou.amount - v.left));
    }
    if (dueOn.value != null && dueOn.value!.isBefore(date.value!)) {
      errors['due'] = AppStrings.errDueEarly;
    }
    if (errors.isNotEmpty) return false;
    if (v == null) {
      final same = store.ious.firstWhereOrNull((i) =>
          i.iou.kind == kind.value &&
          i.iou.amount == a &&
          i.iou.date == date.value &&
          i.iou.person.toLowerCase() == person.text.trim().toLowerCase());
      if (same != null &&
          !await AppOverlay.confirm(
              title: AppStrings.duplicateTitle,
              body: AppStrings.duplicateBody(
                  same.iou.person, Fmt.exact(a!), Fmt.dayShort(same.iou.date)),
              action: AppStrings.addAnyway)) {
        return false;
      }
    }
    await store.repo.saveIou(IousCompanion(
      id: v == null ? const Value.absent() : Value(v.iou.id),
      kind: Value(kind.value),
      person: Value(person.text.trim()),
      amount: Value(a!),
      date: Value(date.value!),
      dueOn: Value(dueOn.value),
      note: Value(note.text.trim()),
    ));
    AppOverlay.toast(AppStrings.saved);
    return true;
  }
}
