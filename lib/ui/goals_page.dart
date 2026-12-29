import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/goal_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import 'form_parts.dart';

IconData goalIcon(GoalKind k) =>
    k == GoalKind.emergency ? Icons.health_and_safety_rounded : Icons.flag_rounded;
String goalName(Goal g) => g.name.isEmpty ? AppStrings.emergencyFund : g.name;

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final hasFund = store.goals.any((g) => g.goal.kind == GoalKind.emergency);
      final month = store.usualMonth;
      return AppPage(
        title: AppStrings.goals,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded,
              label: AppStrings.addGoal,
              primary: true,
              onTap: openGoalForm),
        ],
        children: [
          if (store.goals.isNotEmpty) ...[
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppStrings.savedInGoals, style: context.t.label),
                FittedBox(child: Text(Fmt.money(store.goalsSaved), style: context.t.display)),
                Text(AppStrings.goalsNote, style: context.t.caption),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
          ],
          if (!hasFund) ...[
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  IconBadge(goalIcon(GoalKind.emergency)),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(child: Text(AppStrings.emergencyFund, style: context.t.strong)),
                ]),
                const SizedBox(height: AppDimens.sm),
                Text(
                    month == 0
                        ? AppStrings.emergencyBody
                        : AppStrings.emergencyNeed(
                            Fmt.money(month),
                            AppConstants.emergencyMonths.first,
                            Fmt.money(month * AppConstants.emergencyMonths.first)),
                    style: context.t.body),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.startFund,
                    kind: ButtonKind.soft,
                    onTap: () => openGoalForm(start: GoalKind.emergency)),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
          ],
          if (store.goals.isEmpty)
            EmptyState(
                icon: Icons.flag_rounded,
                title: AppStrings.noGoals,
                body: AppStrings.noGoalsBody,
                action: AppStrings.addGoal,
                onAction: openGoalForm),
          for (final g in store.goals)
            Padding(padding: const EdgeInsets.only(bottom: AppDimens.lg), child: GoalCard(g)),
        ],
      );
    });
  }
}

class GoalCard extends StatelessWidget {
  const GoalCard(this.v, {super.key});
  final GoalView v;

  @override
  Widget build(BuildContext context) {
    final now = Get.find<FinanceStore>().now;
    return Neu(
      onTap: () => openGoal(v.goal.id),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconBadge(goalIcon(v.goal.kind)),
          const SizedBox(width: AppDimens.sm),
          Expanded(child: Text(goalName(v.goal), style: context.t.strong)),
          if (v.reached) Tag(AppStrings.goalReached, context.c.paid, icon: Icons.check_rounded),
        ]),
        const SizedBox(height: AppDimens.sm),
        FittedBox(child: Text(Fmt.money(v.saved), style: context.t.title)),
        if (v.target == 0)
          Text(AppStrings.goalNoTarget, style: context.t.caption)
        else ...[
          Text(AppStrings.goalOf(Fmt.money(v.target)), style: context.t.caption),
          const SizedBox(height: AppDimens.xs),
          AppProgress(v.done),
          const SizedBox(height: AppDimens.xs),
          if (goalLine(v, now) case final s?) Text(s, style: context.t.label),
        ],
      ]),
    );
  }
}

/// What it takes to get there, or when it will be at the present pace.
String? goalLine(GoalView v, DateTime now) {
  final by = v.goal.byDate, month = v.perMonth(now), at = v.expected(now);
  if (v.reached) return null;
  if (by != null && by.isBefore(now)) return AppStrings.goalLate(Fmt.money(v.left));
  if (month != null) return AppStrings.goalPerMonth(Fmt.money(month), Fmt.monthYear(by!));
  return at == null ? null : AppStrings.goalAtPace(Fmt.monthYear(at));
}

Future<void> openGoal(int id) {
  final store = Get.find<FinanceStore>();
  Future<void> move(GoalView v, bool add) => openAmountSheet(
        title: add ? AppStrings.addToGoal : AppStrings.takeFromGoal,
        initial: add ? v.perMonth(store.now) : null,
        max: add ? null : v.saved,
        hint: add ? AppStrings.addToGoalHint : AppStrings.takeFromGoalHint,
        first: addMonths(store.now, -AppConstants.repeatChoices.last),
        last: store.now,
        on: store.now,
        onSave: (a, d, _) async {
          await store.repo.moveGoal(id, add ? a : -a, d);
          final reached = add && !v.reached && v.target > 0 && v.saved + a >= v.target;
          AppOverlay.toast(reached ? AppStrings.goalDone(goalName(v.goal)) : AppStrings.saved);
          return true;
        },
      );
  return AppOverlay.sheet(
    title: store.goal(id) == null ? '' : goalName(store.goal(id)!.goal),
    child: Builder(builder: (context) => Obx(() {
      store.version.value;
      final v = store.goal(id);
      if (v == null) return const SizedBox.shrink();
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Fact(AppStrings.savedLabel, Fmt.money(v.saved), strong: true),
        if (v.target > 0) Fact(AppStrings.goalTarget, Fmt.money(v.target)),
        if (v.goal.months case final n?) Fact(AppStrings.covers, AppStrings.monthsOfCosts(n)),
        if (v.goal.byDate case final d?) Fact(AppStrings.goalBy, Fmt.day(d)),
        if (goalLine(v, store.now) case final s?) Text(s, style: context.t.caption),
        const SizedBox(height: AppDimens.lg),
        AppButton(
            label: AppStrings.addToGoal, icon: Icons.add_rounded, onTap: () => move(v, true)),
        if (v.saved > 0) ...[
          const SizedBox(height: AppDimens.md),
          AppButton(
              label: AppStrings.takeFromGoal,
              kind: ButtonKind.soft,
              onTap: () => move(v, false)),
        ],
        const SizedBox(height: AppDimens.md),
        AppButton(
            label: AppStrings.editGoal,
            kind: ButtonKind.soft,
            onTap: () => openGoalForm(editing: v)),
        const SizedBox(height: AppDimens.md),
        for (final m in v.moves)
          ListRow(
            icon: m.amount < 0 ? Icons.south_west_rounded : Icons.north_east_rounded,
            title: Fmt.exact(m.amount.abs()),
            subtitle: m.opening ? AppStrings.alreadySaved : Fmt.day(m.date),
            trailing: AppIconButton(
                icon: Icons.delete_outline_rounded,
                label: AppStrings.delete,
                onTap: () async {
                  if (await AppOverlay.confirm(
                      title: AppStrings.deleteMove,
                      body: AppStrings.deletePaymentBody,
                      action: AppStrings.delete,
                      danger: true)) {
                    await store.repo.deleteGoalMove(m.id);
                  }
                }),
          ),
      ]);
    })),
  );
}

Future<void> openGoalForm(
        {GoalView? editing, GoalKind start = GoalKind.saving, String? name, int? target}) =>
    AppOverlay.sheet(
      title: editing == null ? AppStrings.addGoal : AppStrings.editGoal,
      child: GetBuilder<GoalForm>(
        init: GoalForm(Get.find(), editing: editing, start: start, name: name, target: target),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors, emergency = f.kind.value == GoalKind.emergency;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (editing == null) ...[
              AppSegmented<GoalKind>(
                  options: GoalKind.values,
                  value: f.kind.value,
                  text: AppStrings.goalKind,
                  onChanged: (k) => f.kind.value = k),
              const SizedBox(height: AppDimens.md),
            ],
            AppField(
                label: AppStrings.goalName,
                controller: f.name,
                hint: emergency ? AppStrings.optional : AppStrings.goalNameHint,
                error: e['name']),
            if (emergency)
              FieldShell(
                label: AppStrings.howBig,
                hint: f.byMonths
                    ? AppStrings.fundIs(Fmt.money(f.months.value! * f.store.usualMonth))
                    : null,
                child: SizedBox(
                  width: double.infinity,
                  child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                    for (final n in AppConstants.emergencyMonths)
                      AppChoiceChip(
                          label: AppStrings.monthsOfCosts(n),
                          selected: f.months.value == n,
                          onTap: () => f.months.value = n),
                    AppChoiceChip(
                        label: AppStrings.ownAmount,
                        selected: f.months.value == null,
                        onTap: () => f.months.value = null),
                  ]),
                ),
              ),
            if (!f.byMonths)
              AppField(
                  label: AppStrings.goalTarget,
                  controller: f.target,
                  money: true,
                  error: e['target']),
            if (editing == null)
              AppField(
                  label: AppStrings.alreadySaved,
                  controller: f.opening,
                  money: true,
                  hint: AppStrings.optional),
            AppDateField(
                label: AppStrings.goalBy,
                value: f.byDate.value,
                hint: AppStrings.optional,
                first: f.byDate.value?.isBefore(f.store.now) ?? false
                    ? f.byDate.value!
                    : f.store.now,
                last: addMonths(f.store.now, AppConstants.maxTenureMonths),
                onChanged: (d) => f.byDate.value = d),
            if (f.byDate.value != null) ...[
              AppButton(
                  label: AppStrings.removeDate,
                  kind: ButtonKind.soft,
                  onTap: () => f.byDate.value = null),
              const SizedBox(height: AppDimens.md),
            ],
            FormButtons(
                save: f.save,
                delete: editing == null
                    ? null
                    : () async {
                        final gone = await f.delete();
                        // Closes the details sheet underneath as well.
                        if (gone) Get.back();
                        return gone;
                      }),
          ]);
        }),
      ),
    );
