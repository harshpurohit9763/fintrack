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
import '../data/database.dart';
import '../domain/enums.dart';
import 'recurring_sheet.dart';

/// Every repeating bill, how often it comes and what it usually costs.
class BillsPage extends StatelessWidget {
  const BillsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final out = store.recurrings.where((r) => r.kind == EntryKind.expense).toList();
      final bills = out.where((r) => r.varies).toList();
      final fixed = store.recurrings.where((r) => !bills.contains(r)).toList();
      return AppPage(
        title: AppStrings.bills,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded,
              label: AppStrings.addBill,
              primary: true,
              onTap: () => openRecurringSheet()),
        ],
        children: [
          if (out.isNotEmpty) ...[
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.billsMonthly, style: context.t.label),
                Text(Fmt.money(store.billsPerMonth()), style: context.t.title),
                Text(AppStrings.billsMonthlyHint, style: context.t.caption),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
          ],
          if (bills.isEmpty)
            EmptyState(
                icon: Icons.receipt_long_rounded,
                title: AppStrings.noBills,
                body: AppStrings.noBillsBody,
                action: AppStrings.addBill,
                onAction: () => openRecurringSheet())
          else
            _BillList(bills),
          if (fixed.isNotEmpty) ...[
            const SectionTitle(AppStrings.regular),
            _BillList(fixed),
          ],
        ],
      );
    });
  }
}

class _BillList extends StatelessWidget {
  const _BillList(this.items);
  final List<Recurring> items;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Neu(
      child: Column(children: [
        for (final r in items)
          ListRow(
            icon: AppIcons.named(store.category(r.categoryId)?.icon ?? ''),
            title: store.billName(r),
            subtitle: [
              '${AppStrings.every(r.everyMonths)}, ${AppStrings.nextIs(Fmt.day(r.nextDate))}',
              [
                if (store.lastPaid(r) case final d?) AppStrings.lastPaidLine(Fmt.day(d)),
                if (r.billedOn case final d?) AppStrings.billedLine(Fmt.day(d)),
              ].join(', '),
            ].where((s) => s.isNotEmpty).join('\n'),
            trailing: MoneyText(Fmt.money(store.estimate(r)), r.kind),
            onTap: () => openRecurringSheet(r),
          ),
      ]),
    );
  }
}
