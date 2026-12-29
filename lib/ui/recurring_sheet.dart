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
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'form_parts.dart';

Future<void> openRecurringSheet([Recurring? r, FormDraft? draft, VoidCallback? onSaved]) => AppOverlay.sheet(
      title: r == null ? AppStrings.addBill : AppStrings.editRepeat,
      child: GetBuilder<RecurringForm>(
        init: RecurringForm(Get.find(), r, draft),
        global: false,
        builder: (f) => Obx(() {
          final now = f.store.now, e = f.errors;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppField(
                label: r == null ? AppStrings.billName : AppStrings.description,
                controller: f.note,
                hint: r == null ? AppStrings.billNameHint : AppStrings.optional,
                error: e['note']),
            AppField(
                label: f.varies.value ? AppStrings.usualAmount : AppStrings.amount,
                controller: f.amount,
                money: true,
                hint: r == null && f.varies.value ? AppStrings.usualAmountHint : null,
                error: e['amount']),
            RepeatFields(
                every: f.every.value,
                onEvery: f.setEvery,
                varies: f.varies.value,
                onVaries: (v) => f.varies.value = v),
            AppDateField(
                label: AppStrings.lastPaidOn,
                value: f.lastPaid.value,
                hint: AppStrings.lastPaidHint,
                first: addMonths(now, -2 * AppConstants.repeatChoices.last),
                last: now,
                onChanged: f.setLastPaid),
            if (f.isExpense)
              AppDateField(
                  label: AppStrings.billDate,
                  value: f.billedOn.value,
                  hint: AppStrings.billDateHint,
                  first: addMonths(now, -2 * AppConstants.repeatChoices.last),
                  last: now,
                  onChanged: f.setBilledOn),
            AppDateField(
                label: AppStrings.nextOn,
                value: f.next.value,
                error: e['next'],
                first: f.next.value?.isBefore(now) ?? false ? f.next.value! : now,
                last: addMonths(now, AppConstants.repeatChoices.last),
                onChanged: f.setNext),
            if (r == null)
              AppSelect<Category>(
                  label: AppStrings.category,
                  value: f.category.value,
                  options: f.store.categoriesOf(EntryKind.expense),
                  text: (c) => c.name,
                  icon: (c) => AppIcons.named(c.icon),
                  error: e['category'],
                  onChanged: (c) => f.category.value = c),
            if (f.isExpense)
              AppSelect<PaymentMode>(
                  label: AppStrings.paidBy,
                  value: f.mode.value,
                  options: PaymentMode.values,
                  text: AppStrings.mode,
                  hint: AppStrings.optional,
                  onChanged: f.pickMode),
            if (f.needsCard)
              AppSelect<CardView>(
                  label: AppStrings.card,
                  value: f.card.value,
                  options: f.store.cards,
                  text: (c) => c.card.name,
                  error: e['card'],
                  onChanged: (c) => f.card.value = c),
            RemindField(selected: f.reminders.toSet(), onToggle: f.toggleReminder),
            FormButtons(
                save: f.save,
                onSaved: onSaved,
                delete: r == null ? null : () => Get.find<MoneyController>().stopRecurring(r),
                deleteLabel: AppStrings.stop),
          ]);
        }),
      ),
    );

/// A repeating entry to confirm. Settling it here records it once.
class RecurringCard extends StatelessWidget {
  const RecurringCard(this.r, {super.key});
  final Recurring r;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>(), money = Get.find<MoneyController>();
    final c = store.category(r.categoryId), usual = Fmt.money(store.estimate(r));
    final early = r.nextDate.isAfter(store.now);
    // Paid ahead of time means paid today at the latest.
    final on = early ? store.now : r.nextDate;
    // A bill that varies never gets a guessed amount saved as the real one.
    void other() => openAmountSheet(
          title: store.billName(r),
          initial: r.varies ? null : r.amount,
          hint: r.varies ? AppStrings.usually(usual) : null,
          on: on,
          first: addMonths(r.nextDate, -1),
          last: store.now,
          keepLabel: r.varies ? null : AppStrings.keepAmount,
          onSave: (a, d, keep) =>
              money.settle(r, record: true, amount: a, date: d, keepAmount: keep),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Neu(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ListRow(
            icon: AppIcons.named(c?.icon ?? ''),
            title: store.billName(r),
            subtitle: early
                ? '${AppStrings.dueOn(Fmt.dayShort(r.nextDate))}, ${AppStrings.inDays(daysBetween(store.now, r.nextDate))}'
                : Fmt.day(r.nextDate),
            trailing: MoneyText(r.varies ? AppStrings.about(usual) : usual, r.kind),
          ),
          const SizedBox(height: AppDimens.xs),
          Row(children: [
            if (!early) ...[
              Expanded(
                  child: AppButton(
                      label: AppStrings.confirmSkip,
                      kind: ButtonKind.soft,
                      onTap: () => money.settle(r, record: false))),
              const SizedBox(width: AppDimens.md),
            ],
            Expanded(
                child: AppButton(
                    label: r.varies
                        ? AppStrings.enterBill
                        : early
                            ? AppStrings.paidAlready
                            : AppStrings.confirmYes,
                    kind: early ? ButtonKind.soft : ButtonKind.primary,
                    onTap: r.varies ? other : () => money.settle(r, record: true, date: on))),
          ]),
          if (!r.varies) SectionLink(AppStrings.recordOther, onTap: other),
        ]),
      ),
    );
  }
}
