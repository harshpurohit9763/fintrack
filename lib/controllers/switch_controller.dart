import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../domain/loan_switch.dart';
import 'finance_store.dart';

/// Compares a loan as it is with a better rate. Nothing here is stored.
class SwitchController extends GetxController {
  SwitchController(this.store, [int? loanId]) {
    final all = loans;
    loan.value = (all.firstWhereOrNull((l) => l.loan.id == loanId) ?? all.firstOrNull)?.loan.id;
    _start();
  }
  final FinanceStore store;

  final loan = RxnInt();
  final keep = SwitchKeep.emi.obs;
  final rate = TextEditingController();
  final charges = TextEditingController(text: Fmt.input(AppConstants.switchCharges));
  final tenure = TextEditingController();
  final _typed = 0.obs;

  /// Loans that can be compared, dearest first.
  List<LoanView> get loans => store.activeLoans
      .where((l) => LoanSwitch.fits(l.terms, l.schedule))
      .toList()
    ..sort((a, b) => b.schedule.currentRate.compareTo(a.schedule.currentRate));

  LoanView? get view => loans.firstWhereOrNull((l) => l.loan.id == loan.value);

  void _start() {
    final v = view;
    if (v == null) return;
    final now = v.schedule.currentRate, better = now - AppConstants.switchBetterBy;
    rate.text = Fmt.number(double.parse((better > 0 ? better : now).toStringAsFixed(2)));
    tenure.text = '${v.schedule.remainingCount}';
  }

  void choose(int id) {
    loan.value = id;
    _start();
  }

  void typed(String _) => _typed.value++;

  String? get rateError {
    _typed.value;
    final r = Fmt.parseRate(rate.text);
    return r == null || r < 0 || r > AppConstants.maxRate ? AppStrings.errRate : null;
  }

  String? get tenureError {
    _typed.value;
    final n = int.tryParse(tenure.text);
    return keep.value != SwitchKeep.newTenure ||
            (n != null && n >= 1 && n <= AppConstants.maxTenureMonths)
        ? null
        : AppStrings.errTenure;
  }

  LoanSwitch? get result {
    final v = view;
    if (v == null || rateError != null || tenureError != null) return null;
    return LoanSwitch.of(v.terms, v.schedule, store.now,
        rate: Fmt.parseRate(rate.text)!,
        charges: Fmt.parseMoney(charges.text) ?? 0,
        keep: keep.value,
        months: int.tryParse(tenure.text));
  }

  @override
  void onClose() {
    rate.dispose();
    charges.dispose();
    tenure.dispose();
    super.onClose();
  }
}
