import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import 'debt_free_page.dart';
import 'invest_page.dart';
import 'loan_form_page.dart';
import 'loan_page.dart';
import 'planner_page.dart';
import 'switch_page.dart';

class LoansTab extends StatelessWidget {
  const LoansTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final active = store.activeLoans;
      final closed = store.loans.where((l) => l.schedule.closed).toList();
      return TabPage(
        title: AppStrings.loans,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded, label: AppStrings.addLoan, primary: true, onTap: openLoanForm),
        ],
        children: [
          if (store.loans.isEmpty)
            EmptyState(
                icon: Icons.account_balance_rounded,
                title: AppStrings.noLoans,
                body: AppStrings.noLoansBody,
                action: AppStrings.addLoan,
                onAction: openLoanForm)
          else
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppStrings.totalPending, style: context.t.label),
                FittedBox(child: Text(Fmt.money(store.totalOwed), style: context.t.display)),
              ]),
            ),
          if (active.isNotEmpty) ...[
            const SizedBox(height: AppDimens.lg),
            Neu(
                onTap: () => Get.to(() => const DebtFreePage()),
                child: DebtFreeSummary(store.debtFree)),
            const SizedBox(height: AppDimens.lg),
            AppButton(
                label: AppStrings.planner,
                icon: Icons.fast_forward_rounded,
                kind: ButtonKind.soft,
                onTap: () => Get.to(() => const PlannerPage())),
            const SizedBox(height: AppDimens.md),
            AppButton(
                label: AppStrings.switchTitle,
                icon: Icons.compare_arrows_rounded,
                kind: ButtonKind.soft,
                onTap: openSwitchPage),
            const SizedBox(height: AppDimens.md),
            AppButton(
                label: AppStrings.investTitle,
                icon: Icons.balance_rounded,
                kind: ButtonKind.soft,
                onTap: openInvestPage),
          ],
          const SizedBox(height: AppDimens.lg),
          for (final l in active) _LoanCard(l),
          if (closed.isNotEmpty) ...[
            SectionTitle(AppStrings.closedLoans),
            for (final l in closed) _LoanCard(l),
          ],
        ],
      );
    });
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard(this.v);
  final LoanView v;

  @override
  Widget build(BuildContext context) {
    final s = v.schedule;
    final r = s.overdue.firstOrNull ?? s.next;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.lg),
      child: Neu(
        onTap: () => Get.to(() => LoanPage(v.loan.id)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            IconBadge(AppIcons.loan(v.loan.category)),
            const SizedBox(width: AppDimens.sm),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(v.loan.name, style: context.t.strong),
                LenderLine(v.loan.lender, Fmt.rate(s.currentRate)),
              ]),
            ),
            if (r != null) Tag.status(context, r.status),
          ]),
          const SizedBox(height: AppDimens.md),
          Text(AppStrings.pendingToday, style: context.t.label),
          FittedBox(child: Text(Fmt.money(s.outstanding), style: context.t.title)),
          const SizedBox(height: AppDimens.xs),
          AppProgress(v.repaid),
          const SizedBox(height: AppDimens.xs),
          Row(children: [
            Expanded(
                child: Text('${Fmt.percent(v.repaid)} ${AppStrings.repaidLabel}',
                    style: context.t.caption)),
            if (r != null)
              Text('${AppStrings.emi} ${Fmt.money(r.emi)}, ${Fmt.dayShort(r.due)}',
                  style: context.t.label.copyWith(color: context.c.status(r.status))),
          ]),
        ]),
      ),
    );
  }
}
