import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/loan_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import 'prepay_form.dart';

Future<void> openLoanEventSheet(LoanView v, LoanEventType type,
        {int? amount,
        double? rate,
        DateTime? on,
        EmiEffect? effect,
        int? every,
        bool repeating = false,
        VoidCallback? onSaved}) =>
    AppOverlay.sheet(
      title: switch (type) {
        LoanEventType.rateChange => AppStrings.changeRoi,
        LoanEventType.prepayment => AppStrings.prepay,
        LoanEventType.correction => AppStrings.correct,
      },
      child: type == LoanEventType.prepayment
          ? PrepayChoice(v,
              amount: amount,
              effect: effect,
              every: every,
              repeating: repeating,
              on: on,
              onSaved: onSaved)
          : LoanEventBody(v, type, rate: rate, on: on, onSaved: onSaved),
    );

class LoanEventBody extends StatelessWidget {
  const LoanEventBody(this.view, this.type, {super.key, this.amount, this.effect, this.rate, this.on, this.onSaved});
  final LoanView view;
  final LoanEventType type;
  final int? amount;
  final double? rate;
  final DateTime? on;
  final EmiEffect? effect;
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context) => GetBuilder<LoanEventForm>(
        init: LoanEventForm(Get.find(), view, type, initial: amount, initialEffect: effect, initialRate: rate, on: on),
        global: false,
        builder: (f) => Obx(() {
          final e = f.errors;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            AppField(
              label: switch (type) {
                LoanEventType.rateChange => AppStrings.newRoi,
                LoanEventType.prepayment => AppStrings.prepayAmount,
                LoanEventType.correction => AppStrings.bankBalance,
              },
              controller: f.value,
              money: !f.isRate,
              decimal: f.isRate,
              suffix: f.isRate ? AppStrings.perYear : null,
              error: e['value'],
              onChanged: (_) => f.changed(),
            ),
            AppDateField(
              label: switch (type) {
                LoanEventType.rateChange => AppStrings.effectiveFrom,
                LoanEventType.prepayment => AppStrings.prepaidOn,
                LoanEventType.correction => AppStrings.balanceOn,
              },
              hint: switch (type) {
                LoanEventType.rateChange => AppStrings.effectiveHint,
                LoanEventType.prepayment => null,
                LoanEventType.correction => AppStrings.balanceHint,
              },
              value: f.date.value,
              first: f.firstDate,
              last: f.lastDate,
              error: e['date'],
              onChanged: f.setDate,
            ),
            if (f.effects.isNotEmpty)
              FieldShell(
                label: f.isRate ? AppStrings.whatChanged : AppStrings.whatDropped,
                error: e['effect'],
                child: Column(children: [
                  for (final x in f.effects) ...[
                    _EffectOption(f, x),
                    const SizedBox(height: AppDimens.sm),
                  ],
                ]),
              ),
            if (f.effect.value == EmiEffect.customEmi)
              AppField(
                  label: AppStrings.bankEmi,
                  controller: f.emi,
                  money: true,
                  error: e['emi'],
                  onChanged: (_) => f.changed()),
            AppButton(
                label: AppStrings.save,
                onTap: () async {
                  if (!await f.save()) return;
                  Get.back();
                  onSaved?.call();
                }),
          ]);
        }),
      );
}

class _EffectOption extends StatelessWidget {
  const _EffectOption(this.f, this.e);
  final LoanEventForm f;
  final EmiEffect e;

  @override
  Widget build(BuildContext context) => Obx(() {
        final on = f.effect.value == e;
        final p = f.previews[e];
        return Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            onTap: () => f.effect.value = e,
            child: Inset(
              outline: on ? context.c.primary : null,
              padding: AppDimens.cardTight,
              child: Row(children: [
                Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                    color: on ? context.c.primary : context.c.inkFaint),
                const SizedBox(width: AppDimens.sm),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(AppStrings.effect(e), style: context.t.strong),
                    Text(AppStrings.effectBody(e), style: context.t.caption),
                    if (p != null) ...[
                      const SizedBox(height: AppDimens.xxs),
                      Text(
                          p.payoff == null
                              ? AppStrings.never
                              : AppStrings.preview(Fmt.money(p.emi), Fmt.monthYear(p.payoff!)),
                          style: context.t.label.copyWith(
                              color: p.payoff == null ? context.c.overdue : context.c.primary)),
                      if (p.payoff != null)
                        Text(AppStrings.previewInterest(Fmt.money(p.interest)),
                            style: context.t.caption),
                    ],
                  ]),
                ),
              ]),
            ),
          ),
        );
      });
}
