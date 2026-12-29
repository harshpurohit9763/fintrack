import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import 'finance_store.dart';
import 'form_errors.dart';

class GoalForm extends GetxController with FormErrors {
  GoalForm(this.store, {this.editing, GoalKind start = GoalKind.saving, String? name, int? target})
      : kind = start.obs,
        name = TextEditingController(text: name),
        target = TextEditingController(text: Fmt.input(target));
  final FinanceStore store;
  final GoalView? editing;

  final Rx<GoalKind> kind;
  final TextEditingController name, target;
  final opening = TextEditingController();

  /// Null means a typed amount.
  final months = RxnInt(AppConstants.emergencyMonths.first);
  final byDate = Rxn<DateTime>();

  bool get byMonths => kind.value == GoalKind.emergency && months.value != null;

  @override
  void onInit() {
    super.onInit();
    watchFields(text: {'name': name, 'target': target}, choices: {'target': months});
    final g = editing?.goal;
    if (g == null) return;
    kind.value = g.kind;
    name.text = g.name;
    target.text = Fmt.input(g.target == 0 ? null : g.target);
    months.value = g.months;
    byDate.value = g.byDate;
  }

  @override
  void onClose() {
    for (final c in [name, target, opening]) {
      c.dispose();
    }
    super.onClose();
  }

  Future<bool> save() async {
    errors.clear();
    final emergency = kind.value == GoalKind.emergency;
    final a = byMonths ? 0 : Fmt.parseMoney(target.text);
    if (!emergency && name.text.trim().isEmpty) errors['name'] = AppStrings.errName;
    if (!byMonths && (a == null || a == 0)) errors['target'] = AppStrings.errAmount;
    if (errors.isNotEmpty) return false;
    await store.repo.saveGoal(
        GoalsCompanion(
          id: editing == null ? const Value.absent() : Value(editing!.goal.id),
          name: Value(name.text.trim()),
          kind: Value(kind.value),
          target: Value(a!),
          months: Value(byMonths ? months.value : null),
          byDate: Value(byDate.value),
        ),
        opening: Fmt.parseMoney(opening.text) ?? 0,
        on: store.now);
    AppOverlay.toast(AppStrings.saved);
    return true;
  }

  Future<bool> delete() async {
    final ok = await AppOverlay.confirm(
        title: AppStrings.deleteGoal,
        body: AppStrings.deleteGoalBody,
        action: AppStrings.delete,
        danger: true);
    if (ok) await store.repo.deleteGoal(editing!.goal.id);
    return ok;
  }
}
