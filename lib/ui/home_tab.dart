import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/prefs.dart';
import '../controllers/settings_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import '../domain/income_split.dart';
import 'cards_page.dart';
import 'debt_free_page.dart';
import 'entry_sheet.dart';
import 'expected_page.dart';
import 'loan_form_page.dart';
import 'loan_page.dart';
import 'prepay_form.dart';
import 'recurring_sheet.dart';
import 'settings_page.dart';
import 'shell.dart';
import 'split_page.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final store = Get.find<FinanceStore>();
    final settings = Get.find<SettingsController>();
    return Obx(() {
      store.version.value;
      final empty = store.loans.isEmpty &&
          store.entries.isEmpty &&
          store.assets.isEmpty &&
          store.cards.isEmpty &&
          store.expected.isEmpty &&
          store.ious.isEmpty;
      final free = store.guiltFree;
      final m = store.summary(store.now);
      final due = store.dues.firstOrNull;
      final insights = store.insights;
      return TabPage(
        title: Fmt.month(store.now),
        actions: [
          AppIconButton(
              icon: Icons.tune_rounded,
              label: AppStrings.settings,
              onTap: () => Get.to(() => const SettingsPage())),
        ],
        children: [
          if (empty)
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.welcome, style: context.t.title),
                const SizedBox(height: AppDimens.xs),
                Text(AppStrings.welcomeBody,
                    style: context.t.body.copyWith(color: context.c.inkSoft)),
                const SizedBox(height: AppDimens.lg),
                AppButton(
                    label: AppStrings.addLoan, onTap: openLoanForm),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.addIncome,
                    kind: ButtonKind.soft,
                    onTap: () => openEntrySheet(kind: EntryKind.income)),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.addExpense, kind: ButtonKind.soft, onTap: openEntrySheet),
              ]),
            )
          else ...[
            Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                    m.income == 0
                        ? AppStrings.goneOut
                        : m.saved < 0
                            ? AppStrings.short
                            : AppStrings.left,
                    style: context.t.label),
                FittedBox(
                    child: Text(Fmt.money(m.income == 0 ? m.out : m.saved.abs()),
                        style: context.t.display.copyWith(
                            color: m.income > 0 && m.saved < 0 ? context.c.overdue : null))),
                Text(
                    m.income == 0
                        ? AppStrings.insNoIncome
                        : AppStrings.incomeOf(Fmt.money(m.income)),
                    style: context.t.label),
                const SizedBox(height: AppDimens.lg),
                FlowBar([
                  FlowPart(AppStrings.emi, m.emi, context.c.upcoming, Fmt.money(m.emi)),
                  FlowPart(AppStrings.spent, m.spend, context.c.spend, Fmt.money(m.spend)),
                  FlowPart(AppStrings.savedLabel, m.saved < 0 ? 0 : m.saved, context.c.income,
                      Fmt.money(m.saved < 0 ? 0 : m.saved)),
                ]),
              ]),
            ),
            const SizedBox(height: AppDimens.lg),
            Row(children: [
              Expanded(
                  child: AppButton(
                      label: AppStrings.expense,
                      icon: Icons.add_rounded,
                      onTap: openEntrySheet)),
              const SizedBox(width: AppDimens.md),
              Expanded(
                  child: AppButton(
                      label: AppStrings.income,
                      icon: Icons.add_rounded,
                      kind: ButtonKind.soft,
                      onTap: () => openEntrySheet(kind: EntryKind.income))),
            ]),
          ],
          if (free != null) ...[
            const SizedBox(height: AppDimens.lg),
            _GuiltFreeCard(free),
          ] else if (!empty && store.splitRules.isEmpty) ...[
            const SizedBox(height: AppDimens.lg),
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.noRules, style: context.t.strong),
                Text(AppStrings.noRulesBody, style: context.t.caption),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.setRules,
                    kind: ButtonKind.soft,
                    onTap: () => Get.to(() => const SplitPage())),
              ]),
            ),
          ],
          if (store.backupDue?.isAfter(store.now) == false) ...[
            const SizedBox(height: AppDimens.lg),
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.backupReminder, style: context.t.strong),
                Text(AppStrings.backupReminderBody, style: context.t.caption),
                const SizedBox(height: AppDimens.sm),
                AppButton(
                    label: AppStrings.createBackup,
                    kind: ButtonKind.soft,
                    onTap: openBackupSheet),
              ]),
            ),
          ],
          if ((store.activeLoans.isNotEmpty ||
                  store.recurrings.isNotEmpty ||
                  store.cards.isNotEmpty) &&
              !settings.remindersAllowed.value) ...[
            const SizedBox(height: AppDimens.lg),
            Neu(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(AppStrings.remindersOff, style: context.t.strong),
                Text(AppStrings.remindersOffBody, style: context.t.caption),
                const SizedBox(height: AppDimens.sm),
                AppButton(label: AppStrings.allow, onTap: settings.allowReminders),
              ]),
            ),
          ],
          if (store.toConfirm.isNotEmpty || store.prepaysDue.isNotEmpty) ...[
            SectionTitle(AppStrings.confirmTitle),
            for (final r in store.toConfirm) RecurringCard(r),
            for (final (l, p) in store.prepaysDue) RepeatPrepayCard(l, p, named: true),
          ],
          if (store.expectedThisMonth.isNotEmpty) ...[
            SectionTitle(AppStrings.expectedIncome,
                action: AppStrings.seeAll, onAction: () => Get.to(() => const ExpectedPage())),
            for (final e in store.expectedThisMonth) ExpectedCard(e),
            Text(
                [
                  AppStrings.expectedNote,
                  if (store.guiltFreeIfReceived case final s? when s.amount > 0)
                    AppStrings.ifReceived(Fmt.money(s.amount)),
                ].join(' '),
                style: context.t.caption),
          ],
          if (store.cardsDue.isNotEmpty) ...[
            SectionTitle(AppStrings.cardBillDue),
            for (final c in store.cardsDue)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimens.md),
                child: CardSummary(c, onTap: () => Get.to(() => CardPage(c.card.id))),
              ),
          ],
          if (store.comingUp.isNotEmpty || store.prepaysSoon.isNotEmpty) ...[
            SectionTitle(AppStrings.comingUp),
            for (final r in store.comingUp) RecurringCard(r),
            for (final (l, p) in store.prepaysSoon) RepeatPrepayCard(l, p, named: true),
          ],
          if (due != null) ...[
            SectionTitle(AppStrings.nextDue,
                action: AppStrings.seeAll, onAction: () => Shell.tab.value = 1),
            DueCard(due.$1),
            if (store.debtFree.ends case final ends?) ...[
              const SizedBox(height: AppDimens.lg),
              Neu(
                child: ListRow(
                    icon: Icons.celebration_rounded,
                    title: AppStrings.debtFree,
                    subtitle:
                        '${Fmt.month(ends)}, ${AppStrings.timeLeft(Fmt.months(monthsBetween(store.now, ends)))}',
                    onTap: () => Get.to(() => const DebtFreePage())),
              ),
            ],
          ],
          if (insights.isNotEmpty) ...[
            SectionTitle(AppStrings.insights),
            InsightList(insights),
          ],
          if (store.totalOwned != 0 || store.totalDebt != 0) ...[
            SectionTitle(AppStrings.netWorth),
            Neu(
              onTap: () => Shell.tab.value = 3,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                FittedBox(child: Text(Fmt.money(store.netWorth), style: context.t.title)),
                const SizedBox(height: AppDimens.xs),
                Fact(AppStrings.owned, Fmt.money(store.totalOwned), color: context.c.income),
                Fact(AppStrings.owed, Fmt.money(store.totalDebt), color: context.c.spend),
              ]),
            ),
          ],
        ],
      );
    });
  }
}

class _GuiltFreeCard extends StatelessWidget {
  const _GuiltFreeCard(this.s);
  final IncomeSplit s;

  @override
  Widget build(BuildContext context) => Neu(
        onTap: () => Get.to(() => const SplitPage()),
        child: Row(children: [
          Expanded(child: GuiltFreeAmount(s)),
          Icon(Icons.chevron_right_rounded, color: context.c.inkFaint),
        ]),
      );
}

/// The most urgent EMI of a loan, coloured by its status.
class DueCard extends StatelessWidget {
  const DueCard(this.view, {super.key});
  final LoanView view;

  @override
  Widget build(BuildContext context) {
    final r = view.schedule.overdue.firstOrNull ?? view.schedule.next;
    if (r == null) return const SizedBox.shrink();
    final now = Get.find<FinanceStore>().now;
    return Neu(
      onTap: () => Get.to(() => LoanPage(view.loan.id)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconBadge(AppIcons.loan(view.loan.category)),
          const SizedBox(width: AppDimens.sm),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(view.loan.name, style: context.t.strong),
              LenderLine(view.loan.lender, Fmt.rate(view.schedule.currentRate)),
            ]),
          ),
          Tag.status(context, r.status),
        ]),
        const SizedBox(height: AppDimens.md),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(Fmt.money(r.emi), style: context.t.title))),
          const SizedBox(width: AppDimens.sm),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(AppStrings.inDays(daysBetween(now, r.due)),
                style: context.t.strong.copyWith(color: context.c.status(r.status))),
            Text(AppStrings.dueOn(Fmt.dayShort(r.due)), style: context.t.caption),
          ]),
        ]),
      ]),
    );
  }
}

class InsightList extends StatelessWidget {
  const InsightList(this.items, {super.key});
  final List<Insight> items;

  @override
  Widget build(BuildContext context) => Neu(
        child: Column(children: [
          for (final (n, i) in items.indexed) ...[
            if (n > 0) const SizedBox(height: AppDimens.md),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(
                  switch (i.tone) {
                    InsightTone.good => Icons.check_circle_rounded,
                    InsightTone.warn => Icons.trending_up_rounded,
                    InsightTone.bad => Icons.error_rounded,
                    InsightTone.info => Icons.info_rounded,
                  },
                  size: AppDimens.iconMd,
                  color: switch (i.tone) {
                    InsightTone.good => context.c.paid,
                    InsightTone.warn => context.c.pending,
                    InsightTone.bad => context.c.overdue,
                    InsightTone.info => context.c.upcoming,
                  }),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(i.title, style: context.t.strong),
                  Text(i.body, style: context.t.caption),
                ]),
              ),
            ]),
          ],
        ]),
      );
}
