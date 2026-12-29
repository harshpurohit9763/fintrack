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
import '../domain/form_draft.dart';
import 'goals_page.dart';
import 'recurring_sheet.dart';

/// Costs that come once in many months, and what to put aside for them.
class YearlyPage extends StatelessWidget {
  const YearlyPage({super.key});

  static void _add([String? name, int every = 12]) => openRecurringSheet(
      null, FormDraft(FormKind.bill, name: name, every: every));

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final all = store.yearlyCosts;
      final year = all.fold(0, (s, r) => s + store.estimate(r) * 12 ~/ r.everyMonths);
      final names = {for (final r in all) store.billName(r).toLowerCase()};
      return AppPage(
        title: AppStrings.yearlyCosts,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded, label: AppStrings.addCost, primary: true, onTap: _add),
        ],
        children: [
          if (all.isEmpty)
            Neu(child: Text(AppStrings.yearlyBody, style: context.t.body))
          else ...[
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.setAsideMonthly, style: context.t.label),
                Text(Fmt.money(store.yearlyPerMonth), style: context.t.title),
                Text(AppStrings.inAYear(Fmt.money(year)), style: context.t.caption),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.saveForThese,
                    kind: ButtonKind.soft,
                    onTap: () => openGoalForm(name: AppStrings.yearlyCosts, target: year)),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
            Neu(
              child: Column(children: [
                for (final r in all)
                  ListRow(
                    icon: AppIcons.named(store.category(r.categoryId)?.icon ?? ''),
                    title: store.billName(r),
                    subtitle:
                        '${AppStrings.every(r.everyMonths)}, ${AppStrings.nextIs(Fmt.day(r.nextDate))}\n'
                        '${AppStrings.haveReady(Fmt.money(store.readyFor(r)))}',
                    trailing: Text(Fmt.money(store.estimate(r)), style: context.t.amount),
                    onTap: () => openRecurringSheet(r),
                  ),
              ]),
            ),
          ],
          SectionTitle(AppStrings.commonCosts),
          Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
            for (final (name, every) in AppStrings.yearlyIdeas)
              if (!names.contains(name.toLowerCase()))
                AppChoiceChip(
                    label: name,
                    icon: Icons.add_rounded,
                    selected: false,
                    onTap: () => _add(name, every)),
          ]),
          const SizedBox(height: AppDimens.lg),
          Text(AppStrings.yearlyNote, style: context.t.caption),
        ],
      );
    });
  }
}
