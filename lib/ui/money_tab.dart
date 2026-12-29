import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/money_controller.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/format.dart';
import '../core/widgets/charts.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/surfaces.dart';
import '../domain/enums.dart';
import 'bills_page.dart';
import 'cards_page.dart';
import 'categories_page.dart';
import 'entry_sheet.dart';
import 'expected_page.dart';
import 'iou_page.dart';
import 'loan_page.dart';
import 'goals_page.dart';
import 'statement_page.dart';
import 'year_page.dart';
import 'yearly_page.dart';

class MoneyTab extends StatefulWidget {
  const MoneyTab({super.key});
  @override
  State<MoneyTab> createState() => _MoneyTabState();
}

class _MoneyTabState extends State<MoneyTab> {
  final _m = Get.find<MoneyController>();
  final _store = Get.find<FinanceStore>();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Obx(() {
        _store.version.value;
        final s = _m.summary;
        final visible = _m.visible;
        return TabPage(
          title: AppStrings.money,
          actions: [
            AppIconButton(
                icon: Icons.category_rounded,
                label: AppStrings.categories,
                onTap: () => Get.to(() => const CategoriesPage())),
            AppIconButton(
                icon: Icons.add_rounded,
                label: AppStrings.addExpense,
                primary: true,
                onTap: openEntrySheet),
          ],
          children: [
            Row(children: [
              AppIconButton(
                  icon: Icons.chevron_left_rounded,
                  label: AppStrings.previousMonth,
                  onTap: () => _m.shift(-1)),
              Expanded(
                  child: Text(Fmt.month(s.month),
                      textAlign: TextAlign.center, style: context.t.heading)),
              Opacity(
                opacity: _m.canGoNext ? 1 : 0.4,
                child: AppIconButton(
                    icon: Icons.chevron_right_rounded,
                    label: AppStrings.nextMonth,
                    onTap: () {
                      if (_m.canGoNext) _m.shift(1);
                    }),
              ),
            ]),
            const SizedBox(height: AppDimens.lg),
            if (s.items.isEmpty)
              EmptyState(
                  icon: Icons.receipt_long_rounded,
                  title: AppStrings.nothingHere,
                  body: AppStrings.nothingHereBody,
                  action: AppStrings.addExpense,
                  onAction: openEntrySheet),
            if (s.items.isEmpty) ...[
              const SizedBox(height: AppDimens.lg),
              const _Accounts(),
            ] else ...[
              if (s.buckets.isNotEmpty) _Breakdown(s),
              SectionTitle(AppStrings.trend),
              Neu(
                child: Column(children: [
                  InOutChart(_m.trend),
                  Row(children: [
                    Dot(context.c.income),
                    const SizedBox(width: AppDimens.xs),
                    Text(AppStrings.inLabel, style: context.t.caption),
                    const SizedBox(width: AppDimens.md),
                    Dot(context.c.spend),
                    const SizedBox(width: AppDimens.xs),
                    Text(AppStrings.outLabel, style: context.t.caption),
                  ]),
                ]),
              ),
              const SizedBox(height: AppDimens.lg),
              const _Accounts(),
              SectionTitle(AppStrings.entries),
              AppSegmented<MoneyFilter>(
                  options: MoneyFilter.values,
                  value: _m.filter.value,
                  text: (f) => switch (f) {
                        MoneyFilter.all => AppStrings.all,
                        MoneyFilter.spent => AppStrings.spentFilter,
                        MoneyFilter.received => AppStrings.received,
                      },
                  onChanged: (f) => _m.filter.value = f),
              const SizedBox(height: AppDimens.md),
              AppField(
                  label: AppStrings.search,
                  controller: _search,
                  onChanged: (q) => _m.query.value = q),
              if (visible.isEmpty)
                Text(AppStrings.noMatch, style: context.t.body)
              else
                Neu(
                  child: Column(children: [
                    for (final i in visible)
                      ListRow(
                        icon: AppIcons.named(i.icon),
                        title: i.note.isEmpty ? i.bucket : i.note,
                        subtitle: [
                          Fmt.dayShort(i.date),
                          if (i.note.isNotEmpty) i.bucket,
                          if (i.entry?.mode != null) AppStrings.mode(i.entry!.mode!),
                        ].join(', '),
                        trailing: MoneyText(
                            '${i.kind == EntryKind.income ? '+' : '−'}${Fmt.exact(i.amount)}',
                            i.kind),
                        onTap: () => i.isLoan
                            ? Get.to(() => LoanPage(i.loanId!))
                            : openEntrySheet(editing: i.entry),
                      ),
                  ]),
                ),
            ],
          ],
        );
      });
}

/// Money that is tracked but is not spending or income by itself.
class _Accounts extends StatelessWidget {
  const _Accounts();

  @override
  Widget build(BuildContext context) => Obx(() {
        final store = Get.find<FinanceStore>();
        store.version.value;
        final people = store.lentOut - store.borrowed;
        return Neu(
          child: Column(children: [
            ListRow(
              icon: Icons.receipt_long_rounded,
              title: AppStrings.bills,
              subtitle: store.recurrings.isEmpty ? null : AppStrings.billsMonthly,
              trailing: store.recurrings.isEmpty
                  ? null
                  : MoneyText(Fmt.money(store.billsPerMonth()), EntryKind.expense),
              onTap: () => Get.to(() => const BillsPage()),
            ),
            ListRow(
              icon: Icons.event_repeat_rounded,
              title: AppStrings.yearlyCosts,
              subtitle: store.yearlyCosts.isEmpty ? null : AppStrings.setAsideMonthly,
              trailing: store.yearlyCosts.isEmpty
                  ? null
                  : MoneyText(Fmt.money(store.yearlyPerMonth), EntryKind.expense),
              onTap: () => Get.to(() => const YearlyPage()),
            ),
            ListRow(
              icon: Icons.flag_rounded,
              title: AppStrings.goals,
              subtitle: store.goals.isEmpty ? AppStrings.goalsHint : AppStrings.savedInGoals,
              trailing: store.goals.isEmpty
                  ? null
                  : Text(Fmt.money(store.goalsSaved), style: context.t.amount),
              onTap: () => Get.to(() => const GoalsPage()),
            ),
            ListRow(
              icon: Icons.event_available_rounded,
              title: AppStrings.expectedIncome,
              subtitle: store.expected.isEmpty
                  ? null
                  : AppStrings.nextIs(Fmt.day(store.expected.first.date)),
              trailing: store.expected.isEmpty
                  ? null
                  : MoneyText(Fmt.money(store.expected.fold(0, (s, e) => s + e.amount)),
                      EntryKind.income),
              onTap: () => Get.to(() => const ExpectedPage()),
            ),
            ListRow(
              icon: Icons.credit_card_rounded,
              title: AppStrings.cards,
              subtitle: store.cards.isEmpty ? null : AppStrings.owedNow,
              trailing: store.cards.isEmpty
                  ? null
                  : Text(Fmt.money(store.cardsOwed), style: context.t.amount),
              onTap: () => Get.to(() => const CardsPage()),
            ),
            ListRow(
              icon: Icons.handshake_rounded,
              title: AppStrings.ious,
              subtitle: people == 0
                  ? null
                  : people > 0
                      ? AppStrings.owedToYou
                      : AppStrings.youOwe,
              trailing: people == 0
                  ? null
                  : Text(Fmt.money(people.abs()), style: context.t.amount),
              onTap: () => Get.to(() => const IouPage()),
            ),
            ListRow(
              icon: Icons.account_balance_rounded,
              title: AppStrings.statementsLabel,
              subtitle: AppStrings.statementsHint,
              onTap: () => Get.to(() => const StatementsPage()),
            ),
            ListRow(
              icon: Icons.summarize_rounded,
              title: AppStrings.yearSummary,
              onTap: () => Get.to(() => const YearPage()),
            ),
          ]),
        );
      });
}

class _Breakdown extends StatelessWidget {
  const _Breakdown(this.s);
  final MonthSummary s;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // The last colour is kept for everything past the largest six.
    final top = s.buckets.take(c.chart.length - 1).toList();
    final rest = s.buckets.skip(top.length).fold<int>(0, (a, b) => a + b.amount);
    return Glass(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(AppStrings.byCategory, style: context.t.heading),
        const SizedBox(height: AppDimens.md),
        Center(
          child: Donut(
            values: [for (final b in top) b.amount, if (rest > 0) rest],
            colors: [for (final (i, _) in top.indexed) c.series(i), if (rest > 0) c.chart.last],
            center: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(AppStrings.totalOut, style: context.t.caption),
              FittedBox(child: Text(Fmt.money(s.out), style: context.t.heading)),
            ]),
          ),
        ),
        const SizedBox(height: AppDimens.md),
        for (final (i, b) in s.buckets.indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDimens.xs),
            child: Column(children: [
              Row(children: [
                Dot(i < top.length ? c.series(i) : c.chart.last),
                const SizedBox(width: AppDimens.xs),
                Expanded(child: Text(b.name, style: context.t.strong)),
                Text(Fmt.money(b.amount), style: context.t.amount),
                SizedBox(
                    width: AppDimens.xxl + AppDimens.xxs,
                    child: Text(Fmt.percent(b.amount / s.out),
                        textAlign: TextAlign.right, style: context.t.caption)),
              ]),
              if (b.budget != null) ...[
                const SizedBox(height: AppDimens.xxs),
                AppProgress(b.amount / b.budget!,
                    color: b.amount > b.budget! ? c.overdue : c.paid),
                Align(
                    alignment: Alignment.centerRight,
                    child: Text(AppStrings.ofBudget(Fmt.money(b.budget!)),
                        style: context.t.caption)),
              ],
            ]),
          ),
      ]),
    );
  }
}
