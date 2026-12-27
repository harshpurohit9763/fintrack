import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import 'form_errors.dart';

/// An amount and a date: bill payments, part payments, confirming a bill.
class AmountForm extends GetxController with FormErrors {
  AmountForm({int? initial, required DateTime on, this.max, required this.onSave})
      : amount = TextEditingController(text: Fmt.input(initial)),
        date = on.obs;

  final TextEditingController amount;
  final Rx<DateTime> date;
  final int? max;
  final keep = false.obs;

  /// Returns false to stay open.
  final Future<bool> Function(int amount, DateTime date, bool keep) onSave;

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {'amount': amount});
  }

  @override
  void onClose() {
    amount.dispose();
    super.onClose();
  }

  Future<bool> save() async {
    errors.clear();
    final a = Fmt.parseMoney(amount.text);
    if (a == null || a == 0) {
      errors['amount'] = AppStrings.errAmount;
    } else if (max != null && a > max!) {
      errors['amount'] = AppStrings.errTooMuch(Fmt.exact(max!));
    }
    return errors.isEmpty && await onSave(a!, date.value, keep.value);
  }
}
