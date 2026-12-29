import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/loan_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/pro_feature.dart';
import '../domain/form_draft.dart';
import 'form_parts.dart';
import 'prepay_form.dart';
import 'pro_page.dart';

/// Opens the form for a new loan.
Future<void> openLoanForm([FormDraft? draft, VoidCallback? onSaved]) async {
  if (await allowPro(ProFeature.loans)) {
    await Get.to(() => LoanFormPage(draft: draft, onSaved: onSaved));
  }
}

class LoanFormPage extends StatelessWidget {
  const LoanFormPage({super.key, this.editing, this.draft, this.onSaved});
  final LoanView? editing;
  final FormDraft? draft;
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context) => GetBuilder<LoanForm>(
        init: LoanForm(Get.find(), editing, draft),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors;
          final now = f.store.now;
          final far = addMonths(now, AppConstants.maxTenureMonths);
          final early = addMonths(now, -AppConstants.maxTenureMonths);
          return AppPage(
            title: editing == null ? AppStrings.addLoan : AppStrings.editLoan,
            bottom: AppButton(
              label: AppStrings.save,
              busy: f.saving.value,
              onTap: () async {
                if (!await f.save()) return;
                Get.back();
                onSaved?.call();
              },
            ),
            children: [
              FieldShell(
                label: AppStrings.loanType,
                error: e['category'],
                child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                  for (final c in LoanCategory.values)
                    AppChoiceChip(
                        label: AppStrings.loanCategory(c),
                        icon: AppIcons.loan(c),
                        selected: f.category.value == c,
                        onTap: () => f.category.value = c),
                ]),
              ),
              if (f.category.value == LoanCategory.topUp && f.parents.isNotEmpty)
                AppSelect<LoanView>(
                    label: AppStrings.parentLoan,
                    value: f.parent.value,
                    options: f.parents,
                    text: (l) => l.loan.name,
                    hint: AppStrings.optional,
                    onChanged: (v) => f.parent.value = v),
              AppField(label: AppStrings.lender, controller: f.lender, error: e['lender']),
              AppField(
                  label: AppStrings.loanName,
                  controller: f.name,
                  hint: AppStrings.loanNameHint),
              AppField(
                  label: AppStrings.loanAmount,
                  controller: f.amount,
                  money: true,
                  error: e['amount'],
                  onChanged: (_) => f.changed()),
              AppField(
                  label: AppStrings.roiYearly,
                  controller: f.rate,
                  decimal: true,
                  suffix: AppStrings.perYear,
                  error: e['rate'],
                  onChanged: (_) => f.changed()),
              AppDateField(
                  label: AppStrings.startedOn,
                  value: f.start.value,
                  first: early,
                  last: addMonths(now, 12),
                  error: e['start'],
                  onChanged: f.setStart),
              AppDateField(
                  label: AppStrings.firstEmiOn,
                  value: f.firstEmi.value,
                  first: f.start.value ?? early,
                  last: addMonths(now, 60),
                  error: e['firstEmi'],
                  hint: AppStrings.firstEmiHint,
                  onChanged: f.setFirstEmi),
              AppField(
                  label: AppStrings.tenure,
                  controller: f.tenure,
                  integer: true,
                  suffix: AppStrings.monthsUnit,
                  error: e['tenure'],
                  onChanged: (_) => f.changed()),
              if (f.firstEmi.value != null)
                AppDateField(
                    label: AppStrings.endsOn,
                    value: f.endDate.value,
                    first: f.firstEmi.value!,
                    last: addMonths(far, 60),
                    hint: AppStrings.endsHint,
                    onChanged: f.setEnd),
              FieldShell(
                label: AppStrings.interestType,
                hint: f.method.value == InterestMethod.reducing
                    ? AppStrings.reducingHint
                    : AppStrings.flatHint,
                child: AppSegmented<InterestMethod>(
                    options: InterestMethod.values,
                    value: f.method.value,
                    text: AppStrings.method,
                    onChanged: (v) {
                      f.method.value = v;
                      f.changed();
                    }),
              ),
              if (f.method.value == InterestMethod.reducing)
                FieldShell(
                  label: AppStrings.restType,
                  hint: AppStrings.restHint,
                  child: AppSegmented<InterestRest>(
                      options: InterestRest.values,
                      value: f.rest.value,
                      text: AppStrings.rest,
                      onChanged: (v) {
                        f.rest.value = v;
                        f.changed();
                      }),
                ),
              Glass(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(AppStrings.yourEmi, style: context.t.label),
                  f.calculatedEmi.value == null
                      ? Text(AppStrings.emiPlaceholder, style: context.t.body)
                      : Text(Fmt.money(f.calculatedEmi.value!), style: context.t.title),
                  const SizedBox(height: AppDimens.xs),
                  AppSwitchRow(
                      label: AppStrings.emiDifferent,
                      value: f.customEmi.value,
                      onChanged: (v) {
                        f.customEmi.value = v;
                        f.changed();
                      }),
                  if (f.customEmi.value) ...[
                    const SizedBox(height: AppDimens.sm),
                    AppField(
                        label: AppStrings.bankEmi,
                        controller: f.emi,
                        money: true,
                        error: e['emi'],
                        onChanged: (_) => f.changed()),
                  ],
                ]),
              ),
              const SizedBox(height: AppDimens.lg),
              if (editing == null && f.pastCount.value > 0)
                FieldShell(
                  label: '${AppStrings.pastTitle(f.pastCount.value)}. ${AppStrings.pastHint}',
                  error: e['past'],
                  child: AppSegmented<PastEmis>(
                      options: PastEmis.values,
                      value: f.past.value,
                      text: (p) =>
                          p == PastEmis.allPaid ? AppStrings.pastAll : AppStrings.pastMe,
                      onChanged: (v) => f.past.value = v),
                ),
              if (editing == null) ...[
                AppSwitchRow(
                    label: AppStrings.alsoExtra,
                    hint: AppStrings.alsoExtraHint,
                    value: f.payExtra.value,
                    onChanged: (v) async =>
                        f.payExtra.value = v && await allowPro(ProFeature.repeatPrepay)),
                const SizedBox(height: AppDimens.lg),
                if (f.payExtra.value)
                  RepeatPrepayFields(f.extra, emptyText: AppStrings.fillLoan),
              ],
              RemindField(selected: f.reminders.toSet(), onToggle: f.toggleReminder),
            ],
          );
        }),
      );
}
