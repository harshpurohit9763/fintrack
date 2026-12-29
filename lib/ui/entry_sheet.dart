import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/money_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import 'form_parts.dart';

Future<void> openEntrySheet(
        {Entry? editing, ExpectedIncome? expecting, EntryKind? kind, bool later = false, FormDraft? draft, VoidCallback? onDone}) =>
    AppOverlay.sheet(
      title: editing != null
          ? AppStrings.editEntry
          : expecting != null
              ? AppStrings.expectedIncome
          : kind == EntryKind.income
              ? AppStrings.addIncome
              : AppStrings.addExpense,
      child: GetBuilder<EntryForm>(
        init: EntryForm(Get.find(),
            editing: editing, expecting: expecting, kind: kind, later: later, draft: draft),
        global: false,
        builder: (f) => EntryFields(f, onSaved: () {
          Get.back();
          onDone?.call();
        }),
      ),
    );

class EntryFields extends StatelessWidget {
  const EntryFields(this.f, {super.key, required this.onSaved, this.quick = false});
  final EntryForm f;
  final VoidCallback onSaved;

  /// Leaves out what is not needed for a fast entry.
  final bool quick;

  @override
  Widget build(BuildContext context) => Obx(() {
        final editing = f.editing;
        final e = f.errors;
        final expense = f.kind.value == EntryKind.expense, later = f.isLater;
        final fresh = editing == null && f.expecting == null;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppField(
              label: AppStrings.amount,
              controller: f.amount,
              money: true,
              autofocus: fresh,
              error: e['amount']),
          AppField(
              label: AppStrings.description, controller: f.note, hint: AppStrings.optional),
          if (f.suggestions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppDimens.md),
              child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                for (final s in f.suggestions)
                  AppChoiceChip(
                      label: s.note,
                      icon: AppIcons.named(f.store.category(s.categoryId)?.icon ?? ''),
                      selected: false,
                      onTap: () => f.useSuggestion(s)),
              ]),
            ),
          FieldShell(
            label: expense ? AppStrings.category : AppStrings.incomeType,
            error: e['category'],
            child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
              for (final c in f.store.categoriesOf(f.kind.value))
                AppChoiceChip(
                    label: c.name,
                    icon: AppIcons.named(c.icon),
                    selected: f.category.value?.id == c.id,
                    onTap: () => f.pickCategory(c)),
            ]),
          ),
          if (!expense && fresh) ...[
            AppSwitchRow(
                label: AppStrings.notYet,
                hint: AppStrings.notYetHint,
                value: later,
                onChanged: f.setLater),
            const SizedBox(height: AppDimens.lg),
          ],
          if (f.needsProperty)
            AppSelect<Asset>(
                label: AppStrings.property,
                value: f.property.value,
                options: f.store.properties,
                text: (a) => a.name,
                hint: AppStrings.optional,
                onChanged: (a) => f.property.value = a),
          if (quick && !f.more.value && !later)
            SectionLink(AppStrings.moreOptions, onTap: () => f.more.value = true)
          else ...[
            AppDateField(
                label: later ? AppStrings.expectedOn : AppStrings.date,
                value: f.date.value,
                first: later
                    ? f.date.value!.isBefore(f.store.now) ? f.date.value! : f.store.now
                    : addMonths(f.store.now, -AppConstants.maxTenureMonths),
                last: later
                    ? addMonths(f.store.now, AppConstants.expectedMonthsAhead)
                    : f.store.now,
                onChanged: (d) => f.date.value = d),
            if (expense)
              AppSelect<PaymentMode>(
                  label: AppStrings.paidBy,
                  value: f.mode.value,
                  options: PaymentMode.values,
                  text: AppStrings.mode,
                  hint: AppStrings.optional,
                  onChanged: f.pickMode),
          ],
          if (f.needsCard)
            AppSelect<CardView>(
                label: AppStrings.card,
                value: f.card.value,
                options: f.store.cards,
                text: (c) => c.card.name,
                error: e['card'],
                onChanged: (c) => f.card.value = c),
          if (f.canRepeat && !quick) ...[
            AppSwitchRow(
                label: AppStrings.repeats,
                hint: AppStrings.repeatsHint,
                value: f.repeat.value,
                onChanged: (v) => f.repeat.value = v),
            const SizedBox(height: AppDimens.lg),
            if (f.repeat.value)
              RepeatFields(
                  every: f.every.value,
                  onEvery: (n) => f.every.value = n,
                  varies: f.varies.value,
                  onVaries: (v) => f.varies.value = v),
            if (f.repeat.value) ...[
              if (expense)
                AppDateField(
                    label: AppStrings.billDate,
                    value: f.billedOn.value,
                    hint: AppStrings.billDateOnly,
                    first: addMonths(f.store.now, -AppConstants.repeatChoices.last),
                    last: f.store.now,
                    onChanged: (d) => f.billedOn.value = d),
              AppDateField(
                  label: AppStrings.nextOn,
                  value: f.nextOn,
                  hint: AppStrings.nextOnHint,
                  first: f.nextOn.isBefore(f.store.now) ? f.nextOn : f.store.now,
                  last: addMonths(f.store.now, 2 * AppConstants.repeatChoices.last),
                  onChanged: (d) => f.chosenNext.value = d),
            ],
            if (f.repeat.value && expense)
              RemindField(selected: f.reminders.toSet(), onToggle: f.toggleReminder),
          ],
          AppButton(
              label: AppStrings.save,
              onTap: () async {
                if (await f.save()) onSaved();
              }),
          if (!fresh) ...[
            const SizedBox(height: AppDimens.md),
            AppButton(
                label: AppStrings.delete,
                kind: ButtonKind.soft,
                onTap: () async {
                  if (await f.delete()) onSaved();
                }),
          ],
        ]);
      });
}
