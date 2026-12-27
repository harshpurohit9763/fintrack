import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/money_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import 'entry_sheet.dart';
import 'form_parts.dart';

/// Income the user is waiting for. None of it is counted until received.
class ExpectedPage extends StatelessWidget {
  const ExpectedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    void add() => openEntrySheet(kind: EntryKind.income, later: true);
    return Obx(() {
      store.version.value;
      final all = store.expected;
      return AppPage(
        title: AppStrings.expectedIncome,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded, label: AppStrings.addExpected, primary: true, onTap: add),
        ],
        children: [
          if (all.isEmpty)
            EmptyState(
                icon: Icons.event_available_rounded,
                title: AppStrings.noExpected,
                body: AppStrings.noExpectedBody,
                action: AppStrings.addExpected,
                onAction: add)
          else ...[
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.totalExpected, style: context.t.label),
                Text(Fmt.money(all.fold(0, (s, e) => s + e.amount)),
                    style: context.t.title.copyWith(color: context.c.income)),
                Text(AppStrings.expectedNote, style: context.t.caption),
              ]),
            ),
            for (final (i, e) in all.indexed) ...[
              if (i == 0 || !all[i - 1].date.sameMonth(e.date)) SectionTitle(Fmt.month(e.date)),
              ExpectedCard(e),
            ],
          ],
        ],
      );
    });
  }
}

class ExpectedCard extends StatelessWidget {
  const ExpectedCard(this.e, {super.key});
  final ExpectedIncome e;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>(), money = Get.find<MoneyController>();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Neu(
        child: Column(children: [
          ListRow(
            icon: AppIcons.named(store.category(e.categoryId)?.icon ?? ''),
            title: store.expectedName(e),
            subtitle:
                '${Fmt.day(e.date)}, ${AppStrings.inDays(daysBetween(store.now, e.date)).toLowerCase()}',
            trailing: MoneyText(Fmt.money(e.amount), EntryKind.income),
            onTap: () => openEntrySheet(expecting: e),
          ),
          const SizedBox(height: AppDimens.xs),
          Row(children: [
            Expanded(
                child: AppButton(
                    label: AppStrings.changeDate,
                    kind: ButtonKind.soft,
                    onTap: () => money.moveExpected(e))),
            const SizedBox(width: AppDimens.md),
            Expanded(
                child: AppButton(
                    label: AppStrings.gotIt,
                    onTap: () => openAmountSheet(
                          title: AppStrings.receivedTitle,
                          initial: e.amount,
                          on: e.date.isAfter(store.now) ? store.now : e.date,
                          first: addMonths(store.now, -AppConstants.expectedMonthsAhead),
                          last: store.now,
                          onSave: (a, d, _) => money.receive(e, a, d),
                        ))),
          ]),
        ]),
      ),
    );
  }
}
