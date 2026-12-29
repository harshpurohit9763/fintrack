import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/amount_form.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/overlays.dart';

/// Which days before a due date to be reminded on.
class RemindField extends StatelessWidget {
  const RemindField(
      {super.key,
      this.label,
      required this.selected,
      required this.onToggle});
  final String? label;
  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) => FieldShell(
        label: label ?? AppStrings.remindMe,
        child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
          for (final d in AppConstants.reminderChoices)
            AppChoiceChip(
                label: AppStrings.remindDay(d),
                selected: selected.contains(d),
                onTap: () => onToggle(d)),
        ]),
      );
}

/// How often something repeats, and whether its amount stays the same.
class RepeatFields extends StatelessWidget {
  const RepeatFields(
      {super.key,
      required this.every,
      required this.onEvery,
      required this.varies,
      required this.onVaries});
  final int every;
  final ValueChanged<int> onEvery;
  final bool varies;
  final ValueChanged<bool> onVaries;

  @override
  Widget build(BuildContext context) => Column(children: [
        FieldShell(
          label: AppStrings.howOften,
          child: SizedBox(
            width: double.infinity,
            child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
              for (final n in AppConstants.repeatChoices)
                AppChoiceChip(
                    label: AppStrings.every(n), selected: every == n, onTap: () => onEvery(n)),
            ]),
          ),
        ),
        AppSwitchRow(
            label: AppStrings.varies,
            hint: AppStrings.variesHint,
            value: varies,
            onChanged: onVaries),
        const SizedBox(height: AppDimens.lg),
      ]);
}

/// Save, and Delete below it when editing. Closes the sheet on success.
class FormButtons extends StatelessWidget {
  const FormButtons({super.key, required this.save, this.onSaved, this.delete, this.label, this.deleteLabel});
  final Future<bool> Function() save;
  final Future<bool> Function()? delete;
  final VoidCallback? onSaved;
  final String? label, deleteLabel;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppButton(
            label: label ?? AppStrings.save,
            onTap: () async {
              if (!await save()) return;
              Get.back();
              onSaved?.call();
            }),
        if (delete != null) ...[
          const SizedBox(height: AppDimens.md),
          AppButton(
              label: deleteLabel ?? AppStrings.delete,
              kind: ButtonKind.soft,
              onTap: () async {
                if (await delete!()) Get.back();
              }),
        ],
      ]);
}

Future<void> openAmountSheet({
  required String title,
  required DateTime first,
  required DateTime last,
  required DateTime on,
  required Future<bool> Function(int amount, DateTime date, bool keep) onSave,
  int? initial,
  int? max,
  String? hint,
  String? keepLabel,
}) =>
    AppOverlay.sheet(
      title: title,
      child: GetBuilder<AmountForm>(
        init: AmountForm(initial: initial, on: on, max: max, onSave: onSave),
        global: false,
        builder: (f) => Obx(() =>
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppField(
                  label: AppStrings.amount,
                  controller: f.amount,
                  money: true,
                  hint: hint,
                  error: f.errors['amount']),
              AppDateField(
                  label: AppStrings.date,
                  value: f.date.value,
                  first: first,
                  last: last,
                  onChanged: (d) => f.date.value = d),
              if (keepLabel != null) ...[
                AppSwitchRow(
                    label: keepLabel,
                    value: f.keep.value,
                    onChanged: (v) => f.keep.value = v),
                const SizedBox(height: AppDimens.lg),
              ],
              FormButtons(save: f.save),
            ])),
      ),
    );
