import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/loan_controller.dart';
import '../controllers/prepay_controller.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../domain/prepay_rule.dart';
import '../domain/pro_feature.dart';
import 'form_parts.dart';
import 'loan_event_sheet.dart';
import 'pro_page.dart';

Future<void> openRepeatPrepaySheet(LoanView v, RepeatPrepay p) => AppOverlay.sheet(
    title: AppStrings.editRepeatPrepay, child: RepeatPrepayBody(v, editing: p));

/// One prepayment or a repeating one, chosen at the top of the same sheet.
class PrepayChoice extends StatefulWidget {
  const PrepayChoice(this.view,
      {super.key,
      this.amount,
      this.effect,
      this.every,
      this.repeating = false,
      this.on,
      this.onSaved});
  final LoanView view;
  final int? amount, every;
  final EmiEffect? effect;
  final bool repeating;
  final DateTime? on;
  final VoidCallback? onSaved;
  @override
  State<PrepayChoice> createState() => _PrepayChoiceState();
}

class _PrepayChoiceState extends State<PrepayChoice> {
  late bool _repeating = widget.repeating;

  @override
  Widget build(BuildContext context) {
    // What came from the planner belongs to the kind chosen there.
    final same = _repeating == widget.repeating;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PrepayKind(value: _repeating, onChanged: (v) => setState(() => _repeating = v)),
      const SizedBox(height: AppDimens.lg),
      _repeating
          ? RepeatPrepayBody(widget.view,
              amount: same ? widget.amount : null,
              effect: widget.effect,
              every: widget.every,
              onSaved: widget.onSaved)
          : LoanEventBody(widget.view, LoanEventType.prepayment,
              amount: same ? widget.amount : null,
              effect: widget.effect,
              on: widget.on,
              onSaved: widget.onSaved),
    ]);
  }
}

class PrepayKind extends StatelessWidget {
  const PrepayKind({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => AppSegmented<bool>(
      options: const [false, true],
      value: value,
      text: (v) => v ? AppStrings.repeatingKind : AppStrings.oneTime,
      onChanged: onChanged);
}

class PrepayEvery extends StatelessWidget {
  const PrepayEvery({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => FieldShell(
        label: AppStrings.howOften,
        child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
          for (final n in AppConstants.prepayEvery)
            AppChoiceChip(
                label: AppStrings.every(n), selected: value == n, onTap: () => onChanged(n)),
        ]),
      );
}

class RepeatPrepayBody extends StatelessWidget {
  const RepeatPrepayBody(this.view,
      {super.key, this.editing, this.amount, this.effect, this.every, this.onSaved});
  final LoanView view;
  final RepeatPrepay? editing;
  final int? amount, every;
  final EmiEffect? effect;
  final VoidCallback? onSaved;

  @override
  Widget build(BuildContext context) => GetBuilder<RepeatPrepayForm>(
        init: RepeatPrepayForm(Get.find(),
            view: view, editing: editing, initial: amount, every: every, effect: effect),
        global: false,
        builder: (f) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          RepeatPrepayFields(f),
          FormButtons(
              save: () async =>
                  (editing != null || await allowPro(ProFeature.repeatPrepay)) && await f.save(),
              onSaved: onSaved,
              delete: editing == null
                  ? null
                  : () => Get.find<LoanController>().stopPrepay(editing!),
              deleteLabel: AppStrings.stop),
        ]),
      );
}

class RepeatPrepayFields extends StatelessWidget {
  const RepeatPrepayFields(this.f, {super.key, this.emptyText});
  final RepeatPrepayForm f;
  final String? emptyText;

  @override
  Widget build(BuildContext context) => Obx(() {
        final e = f.errors, o = f.forecast.value;
        final first = f.firstDate;
        final last = f.lastDate.isBefore(first) ? first : f.lastDate;
        final next = f.next.value;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AppField(
              label: AppStrings.extraEachTime,
              controller: f.amount,
              money: true,
              error: e['amount'],
              onChanged: (_) => f.changed()),
          PrepayEvery(
              value: f.every.value,
              onChanged: (n) {
                f.every.value = n;
                f.changed();
              }),
          AppDateField(
              label: AppStrings.nextPayment,
              value: next,
              first: first,
              last: last,
              error: e['next'],
              onChanged: f.setNext),
          AppField(
              label: AppStrings.stepUp,
              controller: f.stepUp,
              decimal: true,
              suffix: AppStrings.perYear,
              hint: AppStrings.stepUpHint,
              error: e['stepUp'],
              onChanged: (_) => f.changed()),
          FieldShell(
            label: AppStrings.whatDropped,
            hint: AppStrings.effectBody(f.effect.value),
            child: AppSegmented<EmiEffect>(
                options: const [EmiEffect.changeTenure, EmiEffect.changeEmi],
                value: f.effect.value,
                text: AppStrings.effect,
                onChanged: (v) {
                  f.effect.value = v;
                  f.changed();
                }),
          ),
          AppSwitchRow(
              label: AppStrings.untilEnds,
              value: f.untilLoanEnds.value,
              onChanged: (v) {
                f.untilLoanEnds.value = v;
                f.changed();
              }),
          const SizedBox(height: AppDimens.md),
          if (!f.untilLoanEnds.value)
            AppDateField(
                label: AppStrings.lastPayment,
                value: f.ends.value,
                first: next != null && !next.isAfter(last) ? next : first,
                last: last,
                error: e['ends'],
                onChanged: (d) {
                  f.ends.value = d;
                  f.changed();
                }),
          Inset(
            padding: AppDimens.cardTight,
            child: o == null
                ? Text(emptyText ?? AppStrings.fillPlan, style: context.t.body)
                : PrepayOutcome(o, chart: true),
          ),
          if (o != null && f.onTopOfOthers) ...[
            const SizedBox(height: AppDimens.xs),
            Text(AppStrings.onTopOfPlan, style: context.t.caption),
          ],
          const SizedBox(height: AppDimens.lg),
          RemindField(
              label: AppStrings.remindExtra,
              selected: f.reminders.toSet(),
              onToggle: f.toggleReminder),
          Text(AppStrings.planHint, style: context.t.caption),
          const SizedBox(height: AppDimens.lg),
        ]);
      });
}

/// What repeating prepayments do to a loan.
class PrepayOutcome extends StatelessWidget {
  const PrepayOutcome(this.f, {super.key, this.chart = false});
  final PrepayForecast f;
  final bool chart;

  @override
  Widget build(BuildContext context) {
    final before = f.before.payoff, curve = f.curve;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (f.saved != null)
        Fact(AppStrings.savesInterest, Fmt.money(f.saved!),
            color: context.c.income, strong: true),
      Fact(AppStrings.endsWith, f.ends == null ? AppStrings.never : Fmt.monthYear(f.ends!),
          color: f.ends == null ? context.c.overdue : null),
      if (f.ends != null)
        Fact(AppStrings.insteadOf, before == null ? AppStrings.never : Fmt.monthYear(before)),
      if (f.months > 0) Fact(AppStrings.endsEarlier, Fmt.months(f.months)),
      Fact(AppStrings.extraTotal, Fmt.money(f.extra)),
      if (chart && f.ends != null && curve.length > 2) ...[
        const SizedBox(height: AppDimens.sm),
        Text(AppStrings.balanceCurve, style: context.t.label),
        const SizedBox(height: AppDimens.xs),
        CompareChart([
          for (final (d, _, _) in curve) '${d.year}'
        ], [
          (AppStrings.asNow, [for (final (_, b, _) in curve) b]),
          (AppStrings.withExtra, [for (final (_, _, a) in curve) a]),
        ]),
      ],
    ]);
  }
}

/// The repeating prepayments of a loan and what they lead to.
class RepeatPrepaySection extends StatelessWidget {
  const RepeatPrepaySection(this.view, {super.key});
  final LoanView view;

  @override
  Widget build(BuildContext context) {
    final f = view.forecast;
    if (view.prepays.isEmpty) {
      return Neu(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(AppStrings.repeatPrepayBody, style: context.t.body),
          const SizedBox(height: AppDimens.sm),
          AppButton(
              label: AppStrings.setUpPlan,
              kind: ButtonKind.soft,
              onTap: () => openLoanEventSheet(view, LoanEventType.prepayment, repeating: true)),
        ]),
      );
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final p in view.prepays) RepeatPrepayCard(view, p),
      if (f != null)
        Neu(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(AppStrings.ifKeptUp, style: context.t.strong),
            const SizedBox(height: AppDimens.xs),
            PrepayOutcome(f, chart: true),
          ]),
        ),
    ]);
  }
}

/// One repeating prepayment. Confirming it here adds it to the loan once.
class RepeatPrepayCard extends StatelessWidget {
  const RepeatPrepayCard(this.view, this.p, {super.key, this.named = false});
  final LoanView view;
  final RepeatPrepay p;

  /// Shows which loan it is for, outside the loan's own page.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>(), loans = Get.find<LoanController>();
    final open = view.openPrepays.contains(p);
    final due = open && !p.nextDate.isAfter(store.now);
    final early = open && store.prepaySoon(p);
    final amount = view.prepayAmount(p), on = due ? p.nextDate : store.now;
    final paid = view.paidUnder(p);
    final line = AppStrings.repeatLine(Fmt.money(amount), p.everyMonths);
    final when = due
        ? Fmt.day(p.nextDate)
        : '${AppStrings.dueOn(Fmt.day(p.nextDate))}, '
            '${AppStrings.inDays(daysBetween(store.now, p.nextDate))}';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.md),
      child: Neu(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ListRow(
            icon: Icons.event_repeat_rounded,
            title: named ? AppStrings.extraFor(view.loan.name) : line,
            subtitle: open ? when : AppStrings.planFinished,
            trailing: named
                ? MoneyText(Fmt.money(amount), EntryKind.expense)
                : Icon(Icons.edit_rounded, color: context.c.inkFaint),
            onTap: () => openRepeatPrepaySheet(view, p),
          ),
          if (!named) ...[
            if (p.stepUp > 0)
              Text(AppStrings.stepUpLine(Fmt.rate(p.stepUp)), style: context.t.caption),
            if (p.endsOn != null)
              Text(AppStrings.untilLine(Fmt.day(p.endsOn!)), style: context.t.caption),
            if (paid.isNotEmpty)
              Text(
                  AppStrings.paidSoFar(
                      Fmt.money(paid.fold(0, (s, e) => s + e.amount)), paid.length),
                  style: context.t.caption),
          ],
          if (due || early) ...[
            const SizedBox(height: AppDimens.xs),
            Row(children: [
              if (due) ...[
                Expanded(
                    child: AppButton(
                        label: AppStrings.confirmSkip,
                        kind: ButtonKind.soft,
                        onTap: () => loans.settlePrepay(view, p, record: false))),
                const SizedBox(width: AppDimens.md),
              ],
              Expanded(
                  child: AppButton(
                      label: due ? AppStrings.confirmYes : AppStrings.paidAlready,
                      kind: due ? ButtonKind.primary : ButtonKind.soft,
                      onTap: () => loans.settlePrepay(view, p, record: true, date: on))),
            ]),
            SectionLink(AppStrings.recordOther,
                onTap: () => openAmountSheet(
                      title: AppStrings.extraFor(view.loan.name),
                      initial: amount,
                      max: view.schedule.outstanding,
                      on: on,
                      first: view.loan.startDate,
                      last: store.now,
                      onSave: (a, d, _) =>
                          loans.settlePrepay(view, p, record: true, amount: a, date: d),
                    )),
          ],
        ]),
      ),
    );
  }
}
