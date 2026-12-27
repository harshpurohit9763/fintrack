import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/money_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';

Future<void> openEntrySheet({Entry? editing, EntryKind? kind}) => AppOverlay.sheet(
      title: editing != null
          ? AppStrings.editEntry
          : kind == EntryKind.income
              ? AppStrings.addIncome
              : AppStrings.addExpense,
      child: GetBuilder<EntryForm>(
        init: EntryForm(Get.find(), editing: editing, kind: kind),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors;
          final expense = f.kind.value == EntryKind.expense;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppField(
                label: AppStrings.amount,
                controller: f.amount,
                money: true,
                autofocus: editing == null,
                error: e['amount']),
            FieldShell(
              label: expense ? AppStrings.category : AppStrings.incomeType,
              error: e['category'],
              child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                for (final c in f.store.categoriesOf(f.kind.value))
                  AppChoiceChip(
                      label: c.name,
                      icon: AppIcons.named(c.icon),
                      selected: f.category.value?.id == c.id,
                      onTap: () => f.category.value = c),
              ]),
            ),
            AppField(
                label: AppStrings.description, controller: f.note, hint: AppStrings.optional),
            AppDateField(
                label: AppStrings.date,
                value: f.date.value,
                first: addMonths(f.store.now, -AppConstants.maxTenureMonths),
                last: f.store.now,
                onChanged: (d) => f.date.value = d),
            if (expense)
              AppSelect<PaymentMode>(
                  label: AppStrings.paidBy,
                  value: f.mode.value,
                  options: PaymentMode.values,
                  text: AppStrings.mode,
                  hint: AppStrings.optional,
                  onChanged: (m) => f.mode.value = m),
            if (editing == null) ...[
              AppSwitchRow(
                  label: AppStrings.repeats,
                  hint: AppStrings.repeatsHint,
                  value: f.repeat.value,
                  onChanged: (v) => f.repeat.value = v),
              const SizedBox(height: AppDimens.lg),
            ],
            AppButton(
                label: AppStrings.save,
                onTap: () async {
                  if (await f.save()) Get.back();
                }),
            if (editing != null) ...[
              const SizedBox(height: AppDimens.md),
              AppButton(
                  label: AppStrings.delete,
                  kind: ButtonKind.soft,
                  onTap: () async {
                    if (await f.delete()) Get.back();
                  }),
            ],
          ]);
        }),
      ),
    );
