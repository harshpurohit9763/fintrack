import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../domain/loan_switch.dart';
import '../domain/prepay_or_invest.dart';
import 'finance_store.dart';

/// Extra money into the loan, or invested. Nothing here is stored.
class InvestController extends GetxController {
  InvestController(this.store, [int? loanId]) {
    final all = loans;
    loan.value = (all.firstWhereOrNull((l) => l.loan.id == loanId) ?? all.firstOrNull)?.loan.id;
  }
  final FinanceStore store;

  final loan = RxnInt();
  final monthly = true.obs;
  final amount = TextEditingController(text: Fmt.input(AppConstants.repeatStart));
  final gives = TextEditingController(text: Fmt.number(AppConstants.investReturn));
  final tax = TextEditingController(text: Fmt.number(AppConstants.investTax));
  final _typed = 0.obs;

  List<LoanView> get loans =>
      store.activeLoans.where((l) => LoanSwitch.fits(l.terms, l.schedule)).toList();
  LoanView? get view => loans.firstWhereOrNull((l) => l.loan.id == loan.value);

  void typed(String _) => _typed.value++;

  double? _percent(TextEditingController c) {
    _typed.value;
    final v = Fmt.parseRate(c.text);
    return v == null || v < 0 || v > AppConstants.maxRate ? null : v;
  }

  double? get returnRate => _percent(gives);
  double? get taxRate => _percent(tax);
  String? get returnError => returnRate == null ? AppStrings.errRate : null;
  String? get taxError => taxRate == null ? AppStrings.errRate : null;

  int get paise {
    _typed.value;
    return Fmt.parseMoney(amount.text) ?? 0;
  }

  String? get amountError {
    final v = view;
    if (paise == 0) return AppStrings.errAmount;
    return v != null && paise > v.schedule.outstanding
        ? AppStrings.errTooMuch(Fmt.money(v.schedule.outstanding))
        : null;
  }

  PrepayOrInvest? get result {
    final v = view;
    if (v == null || amountError != null || returnError != null || taxError != null) return null;
    return PrepayOrInvest.of(v.terms, v.schedule, store.now,
        amount: paise, monthly: monthly.value);
  }

  @override
  void onClose() {
    for (final c in [amount, gives, tax]) {
      c.dispose();
    }
    super.onClose();
  }
}
