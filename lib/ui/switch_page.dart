import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/switch_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/loan_switch.dart';
import '../domain/pro_feature.dart';
import '../services/finance_tools.dart';
import 'pro_page.dart';

Future<void> openSwitchPage([int? loanId]) async {
  if (await allowPro(ProFeature.loanSwitch)) await Get.to(() => SwitchPage(loanId));
}

class SwitchPage extends StatelessWidget {
  const SwitchPage([this.loanId, Key? key]) : super(key: key);
  final int? loanId;

  @override
  Widget build(BuildContext context) => GetBuilder<SwitchController>(
        init: SwitchController(Get.find<FinanceStore>(), loanId),
        global: false,
        builder: (s) => Obx(() {
          s.store.version.value;
          final loans = s.loans, v = s.view, r = s.result;
          return AppPage(title: AppStrings.switchTitle, children: [
            if (v == null)
              Neu(child: Text(AppStrings.switchNoFit, style: context.t.body))
            else ...[
              Text(AppStrings.switchBody, style: context.t.body),
              const SizedBox(height: AppDimens.lg),
              Glass(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (loans.length > 1)
                    AppSelect<int>(
                        label: AppStrings.whichLoan,
                        value: v.loan.id,
                        options: [for (final l in loans) l.loan.id],
                        text: (id) => s.store.loan(id)?.loan.name ?? '',
                        onChanged: s.choose),
                  Fact(AppStrings.pendingToday, Fmt.money(v.schedule.outstanding)),
                  Fact(AppStrings.roiNow, Fmt.rate(v.schedule.currentRate)),
                  const SizedBox(height: AppDimens.sm),
                  AppField(
                      label: AppStrings.roiOffered,
                      controller: s.rate,
                      decimal: true,
                      suffix: AppStrings.perYear,
                      error: s.rateError,
                      onChanged: s.typed),
                  AppField(
                      label: AppStrings.switchCharges,
                      controller: s.charges,
                      money: true,
                      hint: AppStrings.switchChargesHint,
                      onChanged: s.typed),
                  Text(AppStrings.switchKeep, style: context.t.label),
                  const SizedBox(height: AppDimens.xs),
                  AppSegmented<SwitchKeep>(
                      options: SwitchKeep.values,
                      value: s.keep.value,
                      text: AppStrings.keeps,
                      onChanged: (k) => s.keep.value = k),
                  if (s.keep.value == SwitchKeep.newTenure) ...[
                    const SizedBox(height: AppDimens.md),
                    AppField(
                        label: AppStrings.newTenure,
                        controller: s.tenure,
                        integer: true,
                        suffix: AppStrings.monthsWord,
                        error: s.tenureError,
                        onChanged: s.typed),
                  ],
                ]),
              ),
              if (r != null) ...[const SizedBox(height: AppDimens.lg), _Result(r)],
              const SizedBox(height: AppDimens.lg),
              if (v.openPrepays.isNotEmpty) ...[
                Text(AppStrings.switchNoPlans, style: context.t.caption),
                const SizedBox(height: AppDimens.xs),
              ],
              Text(AppStrings.switchHint, style: context.t.caption),
            ],
          ]);
        }),
      );
}

class _Result extends StatelessWidget {
  const _Result(this.r);
  final LoanSwitch r;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    if (r.after.neverEnds) {
      return Neu(
          child: Text(AppStrings.neverBody, style: context.t.body.copyWith(color: c.overdue)));
    }
    final months = r.monthsToRecover, curve = FinanceTools.switchCurve(r);
    return Neu(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Align(
          alignment: Alignment.centerLeft,
          child: r.worthIt
              ? Tag(AppStrings.worthIt, c.paid, icon: Icons.check_circle_rounded)
              : Tag(AppStrings.notWorthIt, c.overdue, icon: Icons.cancel_rounded),
        ),
        const SizedBox(height: AppDimens.sm),
        Fact(r.net < 0 ? AppStrings.switchCosts : AppStrings.switchNet, Fmt.money(r.net.abs()),
            color: r.net < 0 ? c.overdue : c.income, strong: true),
        Fact(r.interestSaved < 0 ? AppStrings.extraInterest : AppStrings.interestSaved,
            Fmt.money(r.interestSaved.abs())),
        Fact(AppStrings.switchCharges, Fmt.money(r.charges)),
        if (months != null && months > 0) Fact(AppStrings.recoveredIn, Fmt.months(months)),
        const SizedBox(height: AppDimens.sm),
        Fact(AppStrings.emi, AppStrings.nowThen(Fmt.money(r.emiBefore), Fmt.money(r.emiAfter))),
        Fact(AppStrings.payoff,
            AppStrings.nowThen(Fmt.monthYear(r.before.payoff!), Fmt.monthYear(r.after.payoff!))),
        const SizedBox(height: AppDimens.md),
        CompareChart(curve.labels, curve.series),
      ]),
    );
  }
}
