import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/split_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../core/widgets/surfaces.dart';
import '../domain/income_split.dart';
import 'form_parts.dart';

/// The user's own rules for splitting income, and how this month is going.
class SplitPage extends StatelessWidget {
  const SplitPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    return Obx(() {
      store.version.value;
      final s = store.incomeSplit;
      final rest = store.unclaimedShare;
      return AppPage(
        title: AppStrings.splitTitle,
        actions: [
          AppIconButton(
              icon: Icons.add_rounded,
              label: AppStrings.addRule,
              primary: true,
              onTap: openSplitRule),
        ],
        children: [
          if (s.uses.isEmpty)
            EmptyState(
                icon: Icons.pie_chart_rounded,
                title: AppStrings.noRules,
                body: AppStrings.noRulesBody,
                action: AppStrings.addRule,
                onAction: openSplitRule)
          else ...[
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (s.income == 0) ...[
                  Text(AppStrings.guiltFree, style: context.t.label),
                  Text(AppStrings.ofIncome(Fmt.rate(rest)), style: context.t.title),
                  Text(AppStrings.splitNoIncome, style: context.t.caption),
                ] else ...[
                  GuiltFreeAmount(s),
                  const SizedBox(height: AppDimens.md),
                  Fact(AppStrings.monthIncome, Fmt.money(s.income)),
                  Fact(AppStrings.guiltFreeShare(Fmt.rate(rest)), Fmt.money(s.share)),
                  if (s.otherSpent > 0)
                    Fact(AppStrings.outsideSpent, '\u2212${Fmt.money(s.otherSpent)}'),
                  if (s.otherDue > 0)
                    Fact(AppStrings.outsideDue, '\u2212${Fmt.money(s.otherDue)}'),
                  if (s.goalsOver != 0)
                    Fact(s.goalsOver > 0 ? AppStrings.putInGoals : AppStrings.tookFromGoals,
                        '${s.goalsOver > 0 ? '\u2212' : '+'}${Fmt.money(s.goalsOver.abs())}'),
                  if (s.over > 0) Fact(AppStrings.rulesOver, '\u2212${Fmt.money(s.over)}'),
                ],
              ]),
            ),
            SectionTitle(AppStrings.yourRules),
            for (final u in s.uses)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimens.md),
                child: _RuleCard(u, s.income > 0),
              ),
            Text(AppStrings.splitBase, style: context.t.caption),
          ],
        ],
      );
    });
  }
}

class GuiltFreeAmount extends StatelessWidget {
  const GuiltFreeAmount(this.s, {super.key});
  final IncomeSplit s;

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(s.amount < 0 ? AppStrings.overBy : AppStrings.guiltFree, style: context.t.label),
        FittedBox(
            child: Text(Fmt.money(s.amount.abs()),
                style: context.t.title.copyWith(
                    color: s.amount < 0 ? context.c.overdue : context.c.income))),
        if (s.amount > 0)
          Text(AppStrings.perDay(Fmt.money(s.perDay), s.days), style: context.t.caption),
      ]);
}

class _RuleCard extends StatelessWidget {
  const _RuleCard(this.u, this.hasIncome);
  final RuleUse u;
  final bool hasIncome;

  @override
  Widget build(BuildContext context) {
    final r = u.rule, store = Get.find<FinanceStore>();
    final need = store.shareNeeded(r);
    final covers = [
      if (r.emis) AppStrings.emiBucket,
      for (final c in r.categories) ?store.category(c)?.name,
    ].join(', ');
    return Neu(
      onTap: () => openSplitRule(r),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Fact('${r.name}, ${Fmt.rate(r.percent)}', hasIncome ? Fmt.money(u.share) : '',
            strong: true),
        Text(r.keptAside ? AppStrings.keptAside : covers, style: context.t.caption),
        if (hasIncome && !r.keptAside) ...[
          const SizedBox(height: AppDimens.sm),
          AppProgress(u.share == 0 ? 0 : u.used / u.share,
              color: u.over > 0 ? context.c.overdue : null),
          const SizedBox(height: AppDimens.xs),
          Fact(AppStrings.spent, Fmt.money(u.spent)),
          if (u.due > 0) Fact(AppStrings.stillDue, Fmt.money(u.due)),
          if (u.over > 0) ...[
            Fact(AppStrings.overRule, Fmt.money(u.over), color: context.c.overdue),
            if (u.covered > 0) Fact(AppStrings.coveredBy(u.coveredBy!.name), Fmt.money(u.covered)),
            if (u.shortfall > 0) Fact(AppStrings.fromGuiltFree, Fmt.money(u.shortfall)),
          ],
        ],
        if (hasIncome && u.given > 0) Fact(AppStrings.givenAway, Fmt.money(u.given)),
        if (hasIncome && u.over == 0 && (!r.keptAside || u.given > 0))
          Fact(AppStrings.leftInRule, Fmt.money(u.left)),
        if (need != null) ...[
          const SizedBox(height: AppDimens.xs),
          Text(AppStrings.needsShare(Fmt.rate(need)), style: context.t.caption),
          if (need <= r.percent + store.unclaimedShare)
            SectionLink(AppStrings.changeShare(Fmt.rate(need)),
                onTap: () => store.repo.setShare(r.id, need)),
        ],
      ]),
    );
  }
}

Future<void> openSplitRule([SplitRule? editing]) => AppOverlay.sheet(
      title: editing == null ? AppStrings.addRule : AppStrings.editRule,
      child: GetBuilder<SplitForm>(
        init: SplitForm(Get.find(), editing),
        global: false,
        builder: (f) => Obx(() =>
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              AppField(
                  label: AppStrings.ruleName,
                  controller: f.name,
                  hint: AppStrings.ruleNameHint,
                  error: f.errors['name']),
              AppField(
                  label: AppStrings.ruleShare,
                  controller: f.percent,
                  decimal: true,
                  suffix: AppStrings.percentOfIncome,
                  hint: AppStrings.shareLeft(Fmt.rate(f.free)),
                  error: f.errors['percent']),
              FieldShell(
                label: AppStrings.ruleCovers,
                hint: f.someTaken ? AppStrings.ruleCoversTaken : AppStrings.ruleCoversHint,
                child: Wrap(spacing: AppDimens.sm, runSpacing: AppDimens.sm, children: [
                  if (f.emisFree)
                    AppChoiceChip(
                        label: AppStrings.emiBucket,
                        icon: AppIcons.named('loan'),
                        selected: f.emis.value,
                        onTap: f.toggleEmis),
                  for (final c in f.options)
                    AppChoiceChip(
                        label: c.name,
                        icon: AppIcons.named(c.icon),
                        selected: f.chosen.contains(c.id),
                        onTap: () => f.toggle(c.id)),
                ]),
              ),
              if (f.canGoOver && f.covers.length > 1)
                AppSelect<int>(
                    label: AppStrings.coverFrom,
                    value: f.cover.value,
                    options: f.covers,
                    text: f.coverName,
                    hint: AppStrings.coverHint,
                    onChanged: (id) => f.cover.value = id),
              FormButtons(save: f.save, delete: editing == null ? null : f.delete),
            ])),
      ),
    );
