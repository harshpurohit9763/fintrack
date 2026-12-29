import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../domain/income_split.dart';
import 'form_errors.dart';

/// Changes the shares of suggested rules. Saves nothing by itself.
class RulePlanForm extends GetxController with FormErrors {
  RulePlanForm(this.rules);
  final List<SplitRule> rules;
  late final shares = [
    for (final r in rules) TextEditingController(text: Fmt.number(r.percent))
  ];
  final left = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {for (final (i, c) in shares.indexed) '$i': c});
    changed();
  }

  @override
  void onClose() {
    for (final c in shares) {
      c.dispose();
    }
    super.onClose();
  }

  void changed() => left.value = shares.fold(
      AppConstants.fullShare, (s, c) => s - (Fmt.parseRate(c.text) ?? 0));

  /// A share of zero drops the rule. Null when something needs fixing.
  List<SplitRule>? result() {
    errors.clear();
    for (final (i, c) in shares.indexed) {
      final p = Fmt.parseRate(c.text);
      if (p == null || p < 0) errors['$i'] = AppStrings.errShare;
    }
    changed();
    if (errors.isEmpty && left.value < -AppConstants.shareTolerance) {
      errors['${shares.length - 1}'] = AppStrings.errShareOver(Fmt.rate(-left.value));
    }
    if (errors.isNotEmpty) return null;
    return [
      for (final (i, r) in rules.indexed)
        if (Fmt.parseRate(shares[i].text)! > 0) r.copyWith(percent: Fmt.parseRate(shares[i].text))
    ];
  }
}
