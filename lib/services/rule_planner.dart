import 'dart:math' as math;

import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';
import '../domain/income_split.dart';

/// Income rules worked out from what the user earns, owes and spends. Only a
/// suggestion: nothing changes until the user takes it.
class RulePlan {
  const RulePlan(this.text, {this.income = 0, this.rules = const []});
  final String text;
  final int income;
  final List<SplitRule> rules;
}

class RulePlanner {
  RulePlanner(this.store);
  final FinanceStore store;

  /// [typed] is an income the user gave in the message.
  RulePlan plan([int? typed]) {
    final (income, basis) = typed != null ? (typed, AppStrings.incomeTyped) : _income();
    if (income <= 0) return const RulePlan(AppStrings.askIncome);

    double share(num amount) => (amount * 100 / income).ceilToDouble();
    final emis = store.monthlyEmis, extra = store.monthlyPrepays;
    final fixed = _ids(AppConstants.fixedIcons), daily = _ids(AppConstants.dailyIcons);
    final bills = store.usualSpend(fixed), needs = store.usualSpend(daily);
    final emiShare = share(emis + extra), billShare = share(bills);
    final committed = emiShare + billShare;
    if (committed >= AppConstants.fullShare) {
      return RulePlan(AppStrings.rulesNoRoom(
          Fmt.money(emis + extra), Fmt.money(bills), Fmt.money(income)));
    }
    var left = AppConstants.fullShare - committed;
    final known = needs > 0;
    final needShare = math.min(
        left, known ? share(needs) : (left * AppConstants.startingNeeds).roundToDouble());
    left -= needShare;
    final target = store.savingTarget ?? 0;
    // Half of what is left at most, so some guilt-free money remains.
    final saveShare = math.min(target > 0 ? share(target) : AppConstants.startingSavings,
        (left / 2).floorToDouble());

    final rules = <SplitRule>[], why = <String>[];
    void add(String name, double percent, String reason,
        {bool emis = false, Set<int> categories = const {}}) {
      if (percent <= 0) return;
      rules.add(SplitRule(
          id: rules.length + 1, name: name, percent: percent, emis: emis, categories: categories));
      why.add('- **$name:** $reason');
    }

    add(AppStrings.ruleEmis, emiShare,
        extra > 0 ? AppStrings.whyEmisExtra(Fmt.money(emis), Fmt.money(extra)) : AppStrings.whyEmis(Fmt.money(emis)),
        emis: true);
    add(AppStrings.ruleBills, billShare, AppStrings.whyBills(Fmt.money(bills)), categories: fixed);
    add(AppStrings.ruleDaily, needShare,
        known ? AppStrings.whyDaily(Fmt.money(needs)) : AppStrings.whyDailyGuess,
        categories: daily);
    add(AppStrings.ruleSavings, saveShare,
        target > 0 && saveShare >= share(target) ? AppStrings.whyTarget : AppStrings.whySavings);
    return RulePlan(
        [
          basis(Fmt.money(income)),
          '',
          ...why,
          if (left - saveShare < AppConstants.tightShare) ...['', AppStrings.rulesTight],
        ].join('\n'),
        income: income,
        rules: rules);
  }

  Set<int> _ids(Set<String> icons) => {
        for (final c in store.categoriesOf(EntryKind.expense))
          if (c.locked && icons.contains(c.icon)) c.id
      };

  /// What comes in each month, from the best record there is.
  (int, String Function(String)) _income() {
    final past = [
      for (var i = 1; i <= AppConstants.comparisonMonths; i++)
        store.summary(addMonths(store.now.monthStart, -i)).income
    ].where((x) => x > 0).toList();
    if (past.isNotEmpty) {
      return (past.fold(0, (s, x) => s + x) ~/ past.length, AppStrings.incomePast(past.length));
    }
    final repeating = store.recurrings
        .where((r) => r.kind == EntryKind.income)
        .fold(0, (s, r) => s + store.estimate(r) ~/ r.everyMonths);
    if (repeating > 0) return (repeating, AppStrings.incomeRepeating);
    final now = store.summary(store.now).income;
    if (now > 0) return (now, AppStrings.incomeNow);
    return (store.expectedThisMonth.fold(0, (s, e) => s + e.amount), AppStrings.incomeExpected);
  }
}
