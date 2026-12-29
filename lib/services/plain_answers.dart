import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/lang.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';
import '../domain/milestones.dart';
import '../domain/question_words.dart';
import 'finance_tools.dart';

/// Answers the usual questions without an AI model, for phones that cannot run
/// one. It reads the question by rules, asks the same lookups the AI uses, and
/// words the result itself.
class PlainAnswers {
  PlainAnswers(this.tools);
  final FinanceTools tools;
  FinanceStore get store => tools.store;

  /// Null when the question is not one of those it knows.
  ToolResult? answer(String typed) {
    final text = Lang.source(typed);
    tools.question = text;
    final q = text.toLowerCase();
    final rate = double.tryParse(QuestionWords.percent.firstMatch(q)?[1] ?? '');
    final amount = _amount(text);
    bool has(RegExp r) => r.hasMatch(q);

    if (has(QuestionWords.people)) return _people();
    if (has(QuestionWords.move)) return _move(rate, amount);
    if (has(QuestionWords.invest)) return _invest(rate, amount, has(QuestionWords.monthly));
    if (has(QuestionWords.goals)) return _goals();
    if (has(QuestionWords.debtFree) && store.debtFree.ends != null) return _debtFree();
    if (rate != null && has(QuestionWords.loanish)) return _rate(rate);
    if (amount != null && has(QuestionWords.extra)) {
      return has(QuestionWords.monthly) ? _monthly(amount) : _once(amount);
    }
    if (has(QuestionWords.compare) && !has(QuestionWords.loan)) return _compare(q);
    if (has(QuestionWords.safe)) return _safe();
    if (has(QuestionWords.cards)) return _cards();
    if (has(QuestionWords.dues)) return _dues();
    if (has(QuestionWords.assets) && !has(QuestionWords.loan)) return _assets();
    if (has(QuestionWords.loanish)) {
      final later = _later(q);
      return later == null ? _loans(q) : _balance(later);
    }
    if (has(QuestionWords.spending)) return _month(q);
    if (has(QuestionWords.assets)) return _assets();
    return null;
  }

  /// Questions it is sure to know, for a small model to choose from.
  static const known = [
    'How much do I still owe on my loans?',
    'Which bills and EMIs are due soon?',
    'How much can I safely spend?',
    'Where did my money go this month?',
    'Compare my last 3 months',
    'What is my net worth?',
    'Who owes me money?',
    'How much is my credit card bill?',
    'When will I be debt free?',
    'How are my savings goals doing?',
    'Which loan should I pay extra on each month?',
  ];

  // Reading

  int? _amount(String text) {
    final bare = text
        .replaceAll(QuestionWords.percent, ' ')
        .replaceAll(QuestionWords.span, ' ');
    return tools.parser
        .amounts(bare)
        .map((a) => a.$3)
        .where((a) => a >= QuestionWords.leastAmount)
        .firstOrNull;
  }

  /// The loan the question names. Null lets the lookup take the largest.
  String? get _loan {
    final id = store.activeLoans.length < 2 ? null : tools.parser.loanFor(tools.question);
    return id == null ? null : store.loan(id)?.loan.name;
  }

  DateTime? _named(String q, {required bool past}) {
    final m = QuestionWords.month.firstMatch(q);
    if (m == null) return null;
    final month = QuestionWords.months.indexOf(m[1]!.substring(0, 3)) + 1;
    if (m[2] != null) return dateOf(int.parse(m[2]!), month, 1);
    final now = store.now.monthStart, d = dateOf(now.year, month, 1);
    if (past) return d.isAfter(now) ? dateOf(now.year - 1, month, 1) : d;
    return d.isBefore(now) ? dateOf(now.year + 1, month, 1) : d;
  }

  /// A month other than this one that a loan question is about.
  DateTime? _later(String q) {
    final span = QuestionWords.after.firstMatch(q);
    if (span != null) {
      final n = int.parse(span[1]!);
      return addMonths(store.now.monthStart, span[2]!.startsWith('m') ? n : 12 * n);
    }
    final named = _named(q, past: false);
    if (named != null) return named == store.now.monthStart ? null : named;
    final year = QuestionWords.year.firstMatch(q);
    return year == null ? null : dateOf(int.parse(year[1]!), 12, 1);
  }

  // Wording

  ToolResult _say(ToolResult r, List<String> lines) =>
      ToolResult(r.data, blocks: r.blocks, next: r.next, said: lines.join('\n'));

  static String _list(Iterable<Object?> all) => all.map((x) => '- $x').join('\n');

  static ToolResult get _noLoan => ToolResult({}, said: AppStrings.plainNoLoan);

  ToolResult _failed(ToolResult r) =>
      store.activeLoans.isEmpty ? _noLoan : ToolResult(r.data, said: '${r.data['error']}');

  ToolResult _loans(String q) {
    final r = tools.look('loans_today', {}), all = r.data['loans'] as List? ?? const [];
    if (all.isEmpty) return _noLoan;
    bool has(RegExp x) => x.hasMatch(q);
    String about(Map l) {
      final n = l['name'];
      if (has(QuestionWords.ends)) return AppStrings.plainEnds(n, '${l['ends']}');
      if (has(QuestionWords.interest)) return AppStrings.plainInterest(n, '${l['interest_still_to_pay']}');
      if (has(QuestionWords.emi) && l['next_emi'] != null) {
        return AppStrings.plainEmi(n, '${l['next_emi']}');
      }
      if (has(QuestionWords.rate)) return AppStrings.plainRate(n, '${l['roi']}');
      return AppStrings.plainPending(n, '${l['pending_today']}');
    }

    if (all.length > 1) {
      return _say(r, [
        if (r.data['total_pending'] != null && !has(QuestionWords.detail))
          '${AppStrings.plainTotal('${r.data['total_pending']}')}\n',
        _list([for (final l in all) about(l as Map)]),
      ]);
    }
    final l = all.single as Map;
    return _say(r, [
      '${about(l)}\n',
      _list([
        if (!has(QuestionWords.detail) || has(QuestionWords.rate)) ...[
          if (l['next_emi'] != null && !has(QuestionWords.emi)) AppStrings.plainNextEmi('${l['next_emi']}'),
          AppStrings.plainEndsShort('${l['ends']}'),
        ] else
          AppStrings.plainPendingShort('${l['pending_today']}'),
      ]),
    ]);
  }

  ToolResult _balance(DateTime month) {
    final r = tools.look('loan_balance_in_month', {'loan': _loan, 'month': Fmt.iso(month)});
    if (r.data['error'] != null) return _failed(r);
    final repaid = r.data['repaid_between_now_and_then'];
    return _say(r, [
      '${r.data['answer']}'.replaceFirstMapped(Fmt.amount, (m) => '**${m[0]}**'),
      if (_loan == null) ...[for (final o in r.data['other_loans'] as List? ?? const []) '$o'],
      if (repaid != null)
        '\n${AppStrings.plainRepaid('$repaid', '${r.data['interest_paid_between_now_and_then']}')}',
    ]);
  }

  ToolResult _monthly(int amount) {
    final one = _loan != null && !QuestionWords.choosing.hasMatch(tools.question.toLowerCase());
    final r = tools.look('plan_monthly_extra', {'amount': amount / 100, if (one) 'loan': _loan});
    if (r.data['error'] != null) return _failed(r);
    return _say(r, [
      if (r.data['best_way'] != null) '**${r.data['best_way']}**\n',
      if (r.data['why'] != null) '${r.data['why']}\n',
      _list(r.data['what_happens'] as List),
      '\n${AppStrings.plainCharges}',
    ]);
  }

  ToolResult _once(int amount) {
    final r = tools.look('simulate_prepayment', {'loan': _loan, 'amount': amount / 100});
    if (r.data['error'] != null) return _failed(r);
    return _say(r, [
      '${AppStrings.plainOnce('${r.data['prepaid']}', '${r.data['loan']}')}\n',
      '**${AppStrings.plainKeepEmi}**',
      _list(r.data['if_emi_stays_and_tenure_drops'] as List),
      '\n**${AppStrings.plainKeepEnd}**',
      _list(r.data['if_tenure_stays_and_emi_drops'] as List),
    ]);
  }

  ToolResult _rate(double rate) {
    final r = tools.look('simulate_rate_change', {'loan': _loan, 'new_rate': rate});
    if (r.data['error'] != null) return _failed(r);
    return _say(r, [
      '${AppStrings.plainNewRate('${r.data['loan']}', Fmt.rate(rate))}\n',
      '**${AppStrings.plainTenureMoves}**',
      _list(r.data['if_tenure_changes'] as List),
      '\n**${AppStrings.plainEmiMoves}**',
      _list(r.data['if_emi_changes'] as List),
    ]);
  }

  ToolResult _move(double? rate, int? charges) {
    if (store.activeLoans.isEmpty) return _noLoan;
    if (rate == null) return ToolResult({}, said: AppStrings.plainAskRate);
    final r = tools.look('check_loan_switch',
        {'loan': _loan, 'new_rate': rate, if (charges != null) 'charges': charges / 100});
    if (r.data['error'] != null) return _failed(r);
    return _say(r, [
      '**${r.data['answer']}**\n',
      _list(r.data['what_happens'] as List),
      if (charges == null) '\n${AppStrings.plainNoCharges}',
    ]);
  }

  ToolResult _invest(double? gives, int? amount, bool monthly) {
    final r = tools.look('prepay_or_invest', {
      'loan': _loan,
      if (amount != null) 'amount': amount / 100,
      'every_month': monthly,
      'return': ?gives,
    });
    if (r.data['error'] != null) return _failed(r);
    return r;
  }

  ToolResult _goals() {
    final r = tools.look('goals_and_yearly_costs', {});
    final goals = r.data['goals'] as List, yearly = r.data['yearly_costs'] as List;
    String line(Map g) {
      final s = AppStrings.plainGoal('${g['name']}', '${g['saved']}', g['target'] as String?);
      final m = g['needed_each_month'];
      return m == null ? s : AppStrings.plainGoalMonth(s, '$m');
    }

    return _say(r, [
      goals.isEmpty ? AppStrings.plainNoGoals : _list([for (final g in goals) line(g as Map)]),
      if (r.data['emergency_fund'] != null) '\n${r.data['emergency_fund']}',
      if (yearly.isNotEmpty) ...[
        '\n${AppStrings.plainAside('${r.data['put_aside_each_month_for_yearly_costs']}')}',
        _list(yearly),
      ],
    ]);
  }

  ToolResult _debtFree() {
    final r = tools.look('loans_today', {}), d = store.debtFree;
    return _say(r, [
      '${AppStrings.plainDebtFree(Fmt.month(d.ends!))}\n',
      _list([
        for (final m in d.milestones)
          if (!m.done && m.kind != MilestoneKind.debtFree)
            '${AppStrings.milestone(m.kind, m.loan ?? '')}: ${Fmt.monthYear(m.date!)}'
      ]),
    ]);
  }

  ToolResult _month(String q) {
    final now = store.now.monthStart;
    final month =
        _named(q, past: true) ?? (QuestionWords.lastMonth.hasMatch(q) ? addMonths(now, -1) : now);
    final r = tools.look('month_summary', {'month': Fmt.iso(month)}), s = store.summary(month);
    final name = Fmt.month(month);
    if (s.items.isEmpty) return ToolResult(r.data, next: r.next, said: AppStrings.plainEmptyMonth(name));
    final asked = store
            .categoriesOf(EntryKind.expense)
            .where((c) => RegExp('\\b${RegExp.escape(c.name.toLowerCase())}\\b').hasMatch(q))
            .firstOrNull ??
        tools.parser.categoryFor(q, EntryKind.expense);
    if (asked != null && asked.icon != 'other') {
      final spent = s.buckets.where((b) => b.name == asked.name).firstOrNull;
      return ToolResult(r.data, next: r.next, said: [
        AppStrings.plainCategory(Fmt.money(spent?.amount ?? 0), asked.name, name),
        if (asked.budget != null) AppStrings.plainBudget(Fmt.money(asked.budget!)),
      ].join(' '));
    }
    final over = [for (final b in s.buckets) if (b.budget != null && b.amount > b.budget!) b];
    final wantsOver = QuestionWords.over.hasMatch(q);
    return _say(r, [
      if (wantsOver && over.isEmpty)
        '${s.buckets.any((b) => b.budget != null) ? AppStrings.plainNotOver(name) : AppStrings.plainNoBudgets}\n'
      else if (wantsOver)
        '${AppStrings.plainOver(name)}\n'
      else if (QuestionWords.earned.hasMatch(q))
        '${AppStrings.plainEarned(Fmt.money(s.income), name)}\n'
      else if (QuestionWords.saved.hasMatch(q))
        '${s.saved < 0 ? AppStrings.plainShort(Fmt.money(-s.saved), name) : AppStrings.plainSaved(Fmt.money(s.saved), name)}\n'
      else
        '${AppStrings.plainSpent(Fmt.money(s.out), name)}\n',
      _list([
        if (wantsOver && over.isNotEmpty)
          for (final b in over)
            AppStrings.plainOverLine(b.name, Fmt.money(b.amount - b.budget!), Fmt.money(b.budget!))
        else
          for (final b in s.buckets.take(AppConstants.plainTop)) '${b.name}: ${Fmt.money(b.amount)}',
      ]),
    ]);
  }

  ToolResult _compare(String q) {
    final n = int.tryParse(QuestionWords.lastMonths.firstMatch(q)?[1] ?? '') ?? 3;
    final r = tools.look('compare_months', {'months': n});
    return _say(r, [
      _list([
        for (final m in r.data['months'] as List)
          AppStrings.plainMonth('${m['month']}', '${m['income']}', '${m['spending_without_emi']}',
              '${m['loan_payments']}', '${m['saved']}')
      ])
    ]);
  }

  ToolResult _safe() {
    final s = store.guiltFree;
    final next = [AppStrings.askOverspent, AppStrings.askCompare];
    if (s == null) {
      return ToolResult(const {},
          next: next, said: store.splitRules.isEmpty ? AppStrings.plainNoRules : AppStrings.plainNoIncome);
    }
    return ToolResult(const {},
        next: next,
        said: s.amount < 0
            ? AppStrings.plainOverspent(Fmt.money(-s.amount))
            : AppStrings.plainSafe(Fmt.money(s.amount), Fmt.money(s.perDay)));
  }

  ToolResult _dues() {
    final d = tools.call('safe_to_spend_and_dues', {});
    final bills = d['repeating_bills'] as List;
    return ToolResult(d, next: [
      AppStrings.askSafe
    ], said: [
      AppStrings.plainDues('${d['emis_still_due_this_month']}', '${d['repeating_bills_still_due_this_month']}'),
      if (store.dues.isNotEmpty || bills.isNotEmpty) '',
      _list([
        for (final (l, r) in store.dues)
          AppStrings.plainDue('${l.loan.name} ${AppStrings.emi}', Fmt.money(r.emi), Fmt.day(r.due)),
        ...bills,
      ]),
    ].join('\n'));
  }

  ToolResult _cards() => ToolResult(const {}, next: [
        AppStrings.askSafe
      ], said: store.cards.isEmpty
          ? AppStrings.plainNoCards
          : _list([
              for (final c in store.cards)
                AppStrings.plainCard(c.card.name, Fmt.money(c.bill.owed),
                    c.bill.toPay > 0 ? Fmt.money(c.bill.toPay) : null, Fmt.day(c.bill.dueOn))
            ]));

  ToolResult _people() {
    final all = tools.call('safe_to_spend_and_dues', {})['people'] as List;
    return ToolResult(const {},
        said: all.isEmpty ? AppStrings.plainNoPeople : _list(all));
  }

  ToolResult _assets() {
    final r = tools.look('assets', {});
    return _say(r, [
      '${AppStrings.plainNetWorth('${r.data['net_worth']}')}\n',
      _list([
        for (final a in r.data['assets'] as List) '${a['name']}: ${a['value']}',
        AppStrings.plainOwed('${r.data['total_loans']}'),
      ]),
    ]);
  }
}
