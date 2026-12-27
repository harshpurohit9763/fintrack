import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../data/database.dart';
import '../domain/entry_draft.dart';
import '../domain/enums.dart';
import 'finance_store.dart';
import 'form_errors.dart';

/// Corrects an entry read from a chat message. Saves nothing by itself.
class DraftForm extends GetxController with FormErrors {
  DraftForm(this.store, this.draft);
  final FinanceStore store;
  final EntryDraft draft;

  late final amount = TextEditingController(text: Fmt.input(draft.amount));
  late final note = TextEditingController(text: draft.note);
  late final kind = draft.kind.obs;
  late final date = draft.date.obs;
  late final category = Rxn<Category>(store.category(draft.categoryId ?? -1));
  late final mode = Rxn<PaymentMode>(draft.mode);
  late final card = Rxn<CardView>(store.card(draft.cardId));
  late final loan = Rxn<LoanView>(store.loan(draft.loanId ?? -1));

  /// Only what can be recorded: an EMI needs a loan, a card bill a card.
  List<DraftKind> get kinds => [
        DraftKind.expense,
        DraftKind.income,
        if (store.activeLoans.isNotEmpty) DraftKind.emi,
        if (store.cards.isNotEmpty) DraftKind.cardBill,
      ];
  bool get isExpense => kind.value == DraftKind.expense;
  bool get isEntry => isExpense || kind.value == DraftKind.income;
  bool get needsCard =>
      kind.value == DraftKind.cardBill ||
      (isExpense && mode.value == PaymentMode.creditCard && store.cards.isNotEmpty);

  @override
  void onInit() {
    super.onInit();
    watchFields(
        text: {'amount': amount},
        choices: {'category': category, 'card': card, 'loan': loan, 'mode': mode, 'kind': kind});
  }

  @override
  void onClose() {
    amount.dispose();
    note.dispose();
    super.onClose();
  }

  void setKind(DraftKind k) {
    if (k == kind.value) return;
    kind.value = k;
    category.value = null;
    errors.clear();
    if (needsCard && store.cards.length == 1) card.value = store.cards.first;
    if (k == DraftKind.emi && store.activeLoans.length == 1) loan.value = store.activeLoans.first;
  }

  void setMode(PaymentMode m) {
    mode.value = m;
    if (needsCard && store.cards.length == 1) card.value = store.cards.first;
  }

  /// The corrected entry, or null with the fields to fix marked.
  EntryDraft? result() {
    errors.clear();
    final a = Fmt.parseMoney(amount.text);
    if (a == null || a == 0) errors['amount'] = AppStrings.errAmount;
    if (isEntry && category.value == null) errors['category'] = AppStrings.errCategory;
    if (needsCard && card.value == null) errors['card'] = AppStrings.errCategory;
    if (kind.value == DraftKind.emi && loan.value == null) errors['loan'] = AppStrings.errCategory;
    if (errors.isNotEmpty) return null;
    return EntryDraft(
      kind: kind.value,
      amount: a!,
      date: date.value,
      note: isEntry ? note.text.trim() : '',
      categoryId: isEntry ? category.value!.id : null,
      mode: isExpense ? mode.value : null,
      cardId: needsCard ? card.value!.card.id : null,
      loanId: kind.value == DraftKind.emi ? loan.value!.loan.id : null,
    );
  }
}
