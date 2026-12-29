import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/milestones.dart';
import 'planner_page.dart';

/// The day every loan is over, and what comes before it.
class DebtFreePage extends StatelessWidget {
  const DebtFreePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final d = store.debtFree, planned = store.loans.any((l) => l.openPrepays.isNotEmpty);
      return AppPage(title: AppStrings.debtFree, children: [
        if (store.activeLoans.isEmpty)
          Neu(child: Text(AppStrings.loanFree, style: context.t.body))
        else ...[
          Glass(child: DebtFreeSummary(d)),
          const SizedBox(height: AppDimens.lg),
          AppButton(
              label: AppStrings.sooner,
              icon: Icons.fast_forward_rounded,
              onTap: () => Get.to(() => const PlannerPage())),
          SectionTitle(AppStrings.milestones),
          Neu(
            child: Column(children: [
              for (final m in d.milestones)
                ListRow(
                  icon: m.done
                      ? Icons.check_circle_rounded
                      : m.kind == MilestoneKind.debtFree
                          ? Icons.celebration_rounded
                          : Icons.flag_rounded,
                  color: m.done ? context.c.paid : null,
                  title: AppStrings.milestone(m.kind, m.loan ?? ''),
                  subtitle: m.done
                      ? AppStrings.milestoneDone
                      : '${Fmt.monthYear(m.date!)}, ${Fmt.months(monthsBetween(store.now, m.date!))}',
                ),
            ]),
          ),
          const SizedBox(height: AppDimens.lg),
          Text(planned ? AppStrings.debtFreePlanned : AppStrings.debtFreeNote,
              style: context.t.caption),
        ],
      ]);
    });
  }
}

class DebtFreeSummary extends StatelessWidget {
  const DebtFreeSummary(this.d, {super.key});
  final DebtFree d;

  @override
  Widget build(BuildContext context) {
    final now = Get.find<FinanceStore>().now, next = d.next;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(AppStrings.debtFreeIn, style: context.t.label),
      FittedBox(
          child: Text(d.ends == null ? AppStrings.never : Fmt.month(d.ends!),
              style: context.t.title.copyWith(color: d.ends == null ? context.c.overdue : null))),
      Text(
          d.ends == null
              ? AppStrings.debtFreeStuck
              : AppStrings.timeLeft(Fmt.months(monthsBetween(now, d.ends!))),
          style: context.t.caption),
      const SizedBox(height: AppDimens.sm),
      AppProgress(d.repaid),
      const SizedBox(height: AppDimens.xs),
      Text('${Fmt.percent(d.repaid)} ${AppStrings.repaidLabel}', style: context.t.caption),
      if (next != null && next.kind != MilestoneKind.debtFree) ...[
        const SizedBox(height: AppDimens.xs),
        Text(
            AppStrings.nextMilestone(
                AppStrings.milestone(next.kind, next.loan ?? ''), Fmt.monthYear(next.date!)),
            style: context.t.label),
      ],
    ]);
  }
}
