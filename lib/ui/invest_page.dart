import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/invest_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/prepay_or_invest.dart';
import '../domain/pro_feature.dart';
import 'prepay_form.dart';
import 'pro_page.dart';

Future<void> openInvestPage([int? loanId]) async {
  if (await allowPro(ProFeature.invest)) await Get.to(() => InvestPage(loanId));
}

class InvestPage extends StatelessWidget {
  const InvestPage([this.loanId, Key? key]) : super(key: key);
  final int? loanId;

  @override
  Widget build(BuildContext context) => GetBuilder<InvestController>(
        init: InvestController(Get.find<FinanceStore>(), loanId),
        global: false,
        builder: (c) => Obx(() {
          c.store.version.value;
          final v = c.view, r = c.result;
          final fund = c.store.goals
              .any((g) => g.goal.kind == GoalKind.emergency && g.reached);
          return AppPage(title: AppStrings.investTitle, children: [
            if (v == null)
              Neu(child: Text(AppStrings.switchNoFit, style: context.t.body))
            else ...[
              Text(AppStrings.investBody, style: context.t.body),
              const SizedBox(height: AppDimens.lg),
              Glass(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (c.loans.length > 1)
                    AppSelect<int>(
                        label: AppStrings.whichLoan,
                        value: v.loan.id,
                        options: [for (final l in c.loans) l.loan.id],
                        text: (id) => c.store.loan(id)?.loan.name ?? '',
                        onChanged: (id) => c.loan.value = id),
                  Fact(AppStrings.pendingToday, Fmt.money(v.schedule.outstanding)),
                  Fact(AppStrings.roiNow, Fmt.rate(v.schedule.currentRate)),
                  const SizedBox(height: AppDimens.sm),
                  PrepayKind(value: c.monthly.value, onChanged: (m) => c.monthly.value = m),
                  const SizedBox(height: AppDimens.md),
                  AppField(
                      label: c.monthly.value ? AppStrings.extraMonthly : AppStrings.extraOnce,
                      controller: c.amount,
                      money: true,
                      error: c.amountError,
                      onChanged: c.typed),
                  AppField(
                      label: AppStrings.expectedReturn,
                      controller: c.gives,
                      decimal: true,
                      suffix: AppStrings.perYear,
                      hint: AppStrings.expectedReturnHint,
                      error: c.returnError,
                      onChanged: c.typed),
                  AppField(
                      label: AppStrings.taxOnGains,
                      controller: c.tax,
                      decimal: true,
                      suffix: '%',
                      error: c.taxError,
                      onChanged: c.typed),
                ]),
              ),
              if (r != null) ...[
                const SizedBox(height: AppDimens.lg),
                _Result(r, c.returnRate!, c.taxRate!),
              ],
              const SizedBox(height: AppDimens.lg),
              if (!fund) ...[
                Text(AppStrings.fundFirst, style: context.t.label),
                const SizedBox(height: AppDimens.xs),
              ],
              Text(AppStrings.investNote, style: context.t.caption),
            ],
          ]);
        }),
      );
}

class _Result extends StatelessWidget {
  const _Result(this.r, this.gives, this.tax);
  final PrepayOrInvest r;
  final double gives, tax;

  @override
  Widget build(BuildContext context) {
    final a = r.ifPrepaid(gives, tax), b = r.ifInvested(gives, tax);
    final even = r.breakEven(tax);
    final end = Fmt.monthYear(r.before.payoff!);
    return Neu(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(
            a == b
                ? AppStrings.bothSame
                : a > b
                    ? AppStrings.prepayWins(Fmt.money(a - b))
                    : AppStrings.investWins(Fmt.money(b - a), Fmt.rate(gives)),
            style: context.t.heading),
        if (even != null) ...[
          const SizedBox(height: AppDimens.xs),
          Text(AppStrings.breakEven(Fmt.rate(double.parse(even.toStringAsFixed(1)))),
              style: context.t.body),
        ],
        const SizedBox(height: AppDimens.md),
        Text(AppStrings.inHandBy(end), style: context.t.label),
        const SizedBox(height: AppDimens.xs),
        AmountBars([(AppStrings.ifPrepay, a), (AppStrings.ifInvest, b)]),
        const SizedBox(height: AppDimens.md),
        Text(AppStrings.ifPrepay, style: context.t.label),
        Fact(AppStrings.interestSaved, Fmt.money(r.interestSaved), color: context.c.income),
        if (r.monthsEarlier > 0) Fact(AppStrings.endsEarlier, Fmt.months(r.monthsEarlier)),
        Fact(AppStrings.extraTotal, Fmt.money(r.extra)),
        const SizedBox(height: AppDimens.xs),
        Text(AppStrings.sureOrNot, style: context.t.caption),
      ]),
    );
  }
}
