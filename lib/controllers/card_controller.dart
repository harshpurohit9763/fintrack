import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/form_draft.dart';
import 'finance_store.dart';
import 'form_errors.dart';

class CardController extends GetxController {
  CardController(this.store);
  final FinanceStore store;

  Future<bool> pay(CardView c, int amount, DateTime date) async {
    if (c.payments.any((p) => p.amount == amount && p.date == date) &&
        !await AppOverlay.confirm(
            title: AppStrings.duplicateTitle,
            body: AppStrings.duplicateBill(Fmt.exact(amount), Fmt.dayShort(date)),
            action: AppStrings.addAnyway)) {
      return false;
    }
    await store.repo.addCardPayment(c.card.id, amount, date);
    AppOverlay.toast(AppStrings.billPaid);
    return true;
  }

  Future<void> deletePayment(CardPayment p) async {
    if (await AppOverlay.confirm(
        title: AppStrings.deletePayment,
        body: AppStrings.deletePaymentBody,
        action: AppStrings.delete,
        danger: true)) {
      await store.repo.deleteCardPayment(p.id);
    }
  }

  Future<bool> delete(CreditCard c) async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deleteCard,
        body: AppStrings.deleteCardBody(c.name),
        action: AppStrings.delete,
        danger: true);
    if (ok) await store.repo.deleteCard(c.id);
    return ok;
  }
}

class CardForm extends GetxController with FormErrors {
  CardForm(this.store, [this.editing, this.draft]);
  final FormDraft? draft;
  final FinanceStore store;
  final CreditCard? editing;

  final name = TextEditingController();
  final opening = TextEditingController();
  final statementDay = RxnInt();
  final dueDay = RxnInt();
  final reminders = <int>{}.obs;

  DateTime get openedOn => editing?.openedOn ?? store.now;

  @override
  void onInit() {
    super.onInit();
    watchFields(
        text: {'name': name, 'opening': opening},
        choices: {'statement': statementDay, 'due': dueDay});
    final c = editing;
    reminders.addAll(
        FinanceStore.parseDays(c?.reminderDays ?? AppConstants.defaultCardReminders));
    if (c == null) {
      final d = draft;
      if (d == null) return;
      name.text = d.name ?? '';
      opening.text = Fmt.input(d.amount);
      statementDay.value = d.day;
      dueDay.value = d.dueDay;
      return;
    }
    name.text = c.name;
    opening.text = Fmt.input(c.opening);
    statementDay.value = c.statementDay;
    dueDay.value = c.dueDay;
  }

  @override
  void onClose() {
    name.dispose();
    opening.dispose();
    super.onClose();
  }

  void toggleReminder(int d) => reminders.contains(d) ? reminders.remove(d) : reminders.add(d);

  Future<bool> save() async {
    errors.clear();
    final label = name.text.trim();
    final owed = Fmt.parseMoney(opening.text);
    if (label.isEmpty) {
      errors['name'] = AppStrings.errName;
    } else if (store.cards.any((c) =>
        c.card.id != editing?.id && c.card.name.toLowerCase() == label.toLowerCase())) {
      errors['name'] = AppStrings.errCategoryExists;
    }
    if (owed == null) errors['opening'] = AppStrings.errOpening;
    if (statementDay.value == null) errors['statement'] = AppStrings.errDay;
    if (dueDay.value == null) {
      errors['due'] = AppStrings.errDay;
    } else if (dueDay.value == statementDay.value) {
      errors['due'] = AppStrings.errSameDay;
    }
    if (errors.isNotEmpty) return false;
    await store.repo.saveCard(CardsCompanion(
      id: editing == null ? const Value.absent() : Value(editing!.id),
      name: Value(label),
      opening: Value(owed!),
      openedOn: Value(openedOn),
      statementDay: Value(statementDay.value!),
      dueDay: Value(dueDay.value!),
      reminderDays: Value(FinanceStore.joinDays(reminders)),
    ));
    AppOverlay.toast(AppStrings.saved);
    return true;
  }
}
