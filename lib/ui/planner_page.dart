import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/planner_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import 'loan_event_sheet.dart';
import 'prepay_form.dart';

class PlannerPage extends StatelessWidget {
  const PlannerPage({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<PlannerController>(
        init: PlannerController(Get.find<FinanceStore>()),
        global: false,
        builder: (p) => Obx(() {
          p.store.version.value;
          final plans = p.plans;
          final canRank = plans.length > 1 && (plans.first.saved ?? 0) > 0;
          return AppPage(title: AppStrings.planner, children: [
            if (p.store.activeLoans.isEmpty)
              Neu(child: Text(AppStrings.loanFree, style: context.t.body))
            else ...[
              Glass(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PrepayKind(value: p.repeating.value, onChanged: p.setRepeating),
                  const SizedBox(height: AppDimens.lg),
                  AppField(
                      label: p.repeating.value
                          ? AppStrings.plannerRepeat
                          : AppStrings.plannerIntro,
                      controller: p.text,
                      money: true,
                      onChanged: p.typed),
                  AppSlider(
                      label: AppStrings.plannerIntro,
                      value: p.amount.value.toDouble(),
                      max: p.slideMost.toDouble(),
                      text: Fmt.money(p.amount.value),
                      onChanged: p.slide),
                  const SizedBox(height: AppDimens.md),
                  if (p.repeating.value)
                    PrepayEvery(value: p.every.value, onChanged: (n) => p.every.value = n),
                  Text(AppStrings.whatDropped, style: context.t.label),
                  const SizedBox(height: AppDimens.xs),
                  AppSegmented<EmiEffect>(
                      options: const [EmiEffect.changeTenure, EmiEffect.changeEmi],
                      value: p.effect.value,
                      text: AppStrings.effect,
                      onChanged: (e) => p.effect.value = e),
                ]),
              ),
              const SizedBox(height: AppDimens.lg),
              for (final (i, x) in plans.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppDimens.lg),
                  child: _PlanCard(x, best: canRank && i == 0, effect: p.effect.value, every: p.repeating.value ? p.every.value : null),
                ),
              Text(AppStrings.plannerHint, style: context.t.caption),
            ],
          ]);
        }),
      );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard(this.p, {required this.best, required this.effect, this.every});
  final PrepayPlan p;
  final bool best;
  final EmiEffect effect;

  /// Months between payments. Null for a single one.
  final int? every;

  @override
  Widget build(BuildContext context) {
    final l = p.view.loan, now = p.view.schedule;
    return Neu(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconBadge(AppIcons.loan(l.category)),
          const SizedBox(width: AppDimens.sm),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.name, style: context.t.strong),
              Text('${Fmt.money(now.outstanding)}, ${Fmt.rate(now.currentRate)}',
                  style: context.t.caption),
            ]),
          ),
        ]),
        if (best) ...[
          const SizedBox(height: AppDimens.xs),
          Align(
              alignment: Alignment.centerLeft,
              child: Tag(AppStrings.bestChoice, context.c.paid, icon: Icons.star_rounded)),
        ],
        const SizedBox(height: AppDimens.sm),
        if (p.closes) Fact(AppStrings.closesLoan, '${AppStrings.onlyNeeds} ${Fmt.money(p.amount)}'),
        if (p.saved != null)
          Fact(AppStrings.interestSaved, Fmt.money(p.saved!),
              color: context.c.income, strong: true),
        if (p.payoff == null)
          Fact(AppStrings.payoff, AppStrings.never, color: context.c.overdue)
        else if (!p.closes) ...[
          Fact(AppStrings.payoff, Fmt.monthYear(p.payoff!)),
          if (p.months > 0) Fact(AppStrings.endsEarlier, Fmt.months(p.months)),
          if (p.emi != null)
            Fact(effect == EmiEffect.changeEmi ? AppStrings.newEmi : AppStrings.emi,
                Fmt.money(p.emi!)),
        ],
        if (p.extra != null) Fact(AppStrings.extraTotal, Fmt.money(p.extra!)),
        if (p.extra != null && p.view.openPrepays.isNotEmpty)
          Text(AppStrings.onTopOfPlan, style: context.t.caption),
        const SizedBox(height: AppDimens.sm),
        AppButton(
            label: every == null ? AppStrings.recordPrepay : AppStrings.startPlan,
            kind: ButtonKind.soft,
            onTap: () => openLoanEventSheet(p.view, LoanEventType.prepayment,
                amount: p.amount, effect: effect, every: every, repeating: every != null)),
      ]),
    );
  }
}
