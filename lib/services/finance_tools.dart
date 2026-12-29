import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../domain/asset_projection.dart';
import '../domain/entry_draft.dart';
import '../domain/enums.dart';
import '../domain/form_draft.dart';
import '../domain/extra_plan.dart';
import '../domain/income_split.dart';
import '../domain/loan_engine.dart';
import '../domain/loan_switch.dart';
import '../domain/reply.dart';
import 'entry_parser.dart';
import 'form_reader.dart';
import 'rule_planner.dart';

/// Figures for the AI to put into words, with what the app draws below the
/// answer and the questions it offers next.
class ToolResult {
  const ToolResult(this.data,
      {this.blocks = const [], this.next = const [], this.drafts = const [], this.forms = const [], this.said});
  final Map<String, dynamic> data;
  final List<ReplyBlock> blocks;
  final List<String> next;
  final List<EntryDraft> drafts;
  final List<FormDraft> forms;

  /// The app's own words, shown in place of the AI's.
  final String? said;
}

class ToolSpec {
  const ToolSpec(this.name, this.description, this.properties, this.run);
  final String name;
  final String description;
  final Map<String, dynamic> properties;
  final ToolResult Function(Map<String, dynamic> args) run;

  Map<String, dynamic> get schema => {'type': 'object', 'properties': properties};
}

/// Everything the AI can look up. The app does all arithmetic and hands over
/// finished figures, so the model only has to read them out.
class FinanceTools {
  FinanceTools(this.store);
  final FinanceStore store;

  static const _loanArg = {
    'loan': {'type': 'string', 'description': 'Loan name. Leave out for the largest loan.'}
  };

  late final specs = <ToolSpec>[
    ToolSpec(
        'month_summary',
        'Income, spending by category, EMIs and savings for one month.',
        {
          'month': {'type': 'string', 'description': 'YYYY-MM. Leave out for this month.'}
        },
        (a) => _month(_parseMonth(a['month']))),
    ToolSpec(
        'compare_months',
        'Income, spending, EMIs and savings for each of the last few months.',
        {
          'months': {'type': 'integer', 'description': 'How many months, 2 to 12.'}
        },
        _compare),
    ToolSpec('loans_today', 'All loans as they stand today: pending balance, ROI, next EMI, payoff date. Not for any other date.', {},
        (_) => _loansToday()),
    ToolSpec(
        'loan_balance_in_month',
        'What is or was still owed on a loan at the end of a past or future month. Use whenever the question names a month or year.',
        {
          ..._loanArg,
          'month': {
            'type': 'string',
            'description': 'YYYY-MM. For the end of a year use its December, such as 2030-12.'
          }
        },
        _balanceOn),
    ToolSpec(
        'plan_monthly_extra',
        'Paying an extra amount EVERY MONTH on top of the EMIs. Finds which loan to pay first and '
            'how to split a monthly budget, what is pending after 1, 3 and 5 years, and the interest saved.',
        {
          'amount': {'type': 'number', 'description': 'Rupees every month, such as 10000.'},
          'loan': {'type': 'string', 'description': 'Only if the user wants one loan. Leave out to plan across all loans.'}
        },
        _extra),
    ToolSpec(
        'simulate_prepayment',
        'What happens if the user prepays an amount ONCE on a loan today.',
        {
          ..._loanArg,
          'amount': {'type': 'number', 'description': 'Rupees. 1 lakh is 100000.'}
        },
        _prepay),
    ToolSpec(
        'simulate_rate_change',
        'What happens if the ROI of a loan changes today.',
        {
          ..._loanArg,
          'new_rate': {'type': 'number', 'description': 'New yearly ROI in percent.'}
        },
        _rate),
    ToolSpec(
        'check_loan_switch',
        'Whether moving a loan to another bank, or getting a lower ROI from the same bank, is worth its charges.',
        {
          ..._loanArg,
          'new_rate': {'type': 'number', 'description': 'The ROI offered, in percent.'},
          'charges': {'type': 'number', 'description': 'All charges for the move in rupees, if the user named them.'}
        },
        _switch),
    ToolSpec(
        'safe_to_spend_and_dues',
        'What can still be spent this month, unpaid credit card bills, repeating bills coming up, and money lent to or borrowed from people.',
        {},
        (_) => ToolResult(_dues(), next: const [AppStrings.askOverspent, AppStrings.askCompare])),
    ToolSpec('assets', 'Property and investments, their growth forecast, and net worth.', {},
        (_) => ToolResult(_assets(), next: const [AppStrings.askSafe])),
    ToolSpec(
        'add_entries',
        'The user wants something recorded or added: spending, income, a loan, an asset, a bill, '
            'a credit card, money lent or borrowed, a prepayment or an ROI change. '
            'Shows them a form or cards to check. Not for questions.',
        {
          'what': {
            'type': 'string',
            'enum': ['spending', 'income', 'loan', 'asset', 'bill', 'card', 'lent_or_borrowed', 'prepayment', 'roi_change']
          }
        },
        _add),
    ToolSpec('suggest_income_rules',
        'Suggests how to split the user\'s income between EMIs, bills, needs and savings.', {},
        (_) => suggestRules()),
  ];

  late final parser = EntryParser(store);
  late final reader = FormReader(parser);
  late final planner = RulePlanner(store);

  /// The message being answered, for tools that read it themselves.
  String question = '';

  static const _kinds = {
    'loan': FormKind.loan,
    'asset': FormKind.asset,
    'bill': FormKind.bill,
    'card': FormKind.card,
    'lent_or_borrowed': FormKind.iou,
    'prepayment': FormKind.prepay,
    'roi_change': FormKind.rate,
  };

  /// Rules for the user to take, change or turn down.
  ToolResult suggestRules([int? income]) {
    final p = planner.plan(income);
    return ToolResult({'result': 'Shown to the user.'},
        said: p.rules.isEmpty ? p.text : '${p.text}\n\n${AppStrings.rulesAsked}',
        forms: [
          if (p.rules.isNotEmpty)
            FormDraft(FormKind.rules, amount: p.income, rules: SplitRule.encode(p.rules))
        ]);
  }

  ToolResult _add(Map<String, dynamic> a) {
    final kind = _kinds[a['what']];
    var (:forms, :rest) = reader.read(question);
    if (forms.isEmpty && kind != null) {
      if (store.activeLoans.isEmpty && (kind == FormKind.prepay || kind == FormKind.rate)) {
        return const ToolResult({'error': 'The user has no loan yet.'});
      }
      forms = [reader.of(kind, question)];
      rest = '';
    }
    final found = parser.parse(rest);
    if (forms.isNotEmpty) {
      return ToolResult(const {'result': 'A form is shown. Nothing is saved yet.'},
          drafts: found, forms: forms, said: AppStrings.checkForms(forms.length));
    }
    return ToolResult(
        found.isEmpty
            ? {'error': 'Ask the user to write each amount with what it was for.'}
            : {'result': '${found.length} cards are shown. Ask the user to check them. Nothing is saved yet.'},
        drafts: found,
        said: found.isEmpty ? null : AppStrings.checkCards(found.length));
  }

  Map<String, dynamic> call(String name, Map<String, dynamic> args) => look(name, args).data;

  ToolResult look(String name, Map<String, dynamic> args) {
    for (final s in specs) {
      if (s.name == name) {
        try {
          return s.run(args);
        } catch (_) {
          return const ToolResult({'error': 'Could not read those arguments.'});
        }
      }
    }
    return const ToolResult({'error': 'Unknown tool.'});
  }

  String get instructions => '''
You are the assistant inside FinTrack, a private offline finance app. Today is ${Fmt.iso(store.now)}. Currency is Indian rupees.
Call a tool to get figures before answering anything about the user's money. Copy figures from the tool result exactly, with what they belong to. Repeat best_way and what_happens faithfully when given. Never calculate, estimate or invent a figure.
${_loanLine}For a balance in any named month or year call loan_balance_in_month yourself. Never mention tools to the user. A figure from one date is never the answer for another date. If a tool result does not hold the answer, say what the user should add in the app.
Answer only what was asked, in plain words a person who knows nothing about loans can follow, in 40 to 120 words:
- First one or two sentences with the direct answer, the key figure in **bold**.
- Then, only if they add something new, a few bullet points with other figures that matter to this question and why.
- Say each figure and each fact once. Never repeat a sentence, and never repeat what you already said earlier in this chat.
- No section on what to do next, no general advice such as reviewing a budget or tracking progress, and nothing about loans the user did not ask about.
- If one suggestion with a real figure would clearly save money, end with one line starting **Tip:**. Otherwise leave it out.
No tables. The app draws charts below your answer, so do not describe or promise charts.
Do not recommend specific stocks, funds or other investments.''';

  String get _loanLine {
    final all = _byBalance;
    if (all.isEmpty) return 'The user has no loans yet.\n';
    return 'The user has these loans, largest first: ${all.map((l) => l.loan.name).join(', ')}. '
        'If they do not say which, use the first one. Never ask which loan.\n';
  }

  List<LoanView> get _byBalance => store.loans.toList()
    ..sort((a, b) => b.schedule.outstanding.compareTo(a.schedule.outstanding));

  DateTime _parseMonth(Object? v) {
    final text = '${v ?? ''}'.trim();
    if (RegExp(r'^\d{4}$').hasMatch(text)) return dateOf(int.parse(text), 12, 1);
    final m = RegExp(r'^(\d{4})-(\d{1,2})').firstMatch(text);
    return m == null
        ? store.now.monthStart
        : dateOf(int.parse(m[1]!), int.parse(m[2]!), 1);
  }

  num _num(Object? v) => v is num ? v : num.parse('$v'.replaceAll(RegExp(r'[^0-9.]'), ''));

  LoanView? _find(Object? name) {
    final q = '${name ?? ''}'.toLowerCase().trim();
    final all = _byBalance;
    if (all.isEmpty) return null;
    if (q.isEmpty) return all.first;
    for (final l in all) {
      final n = l.loan.name.toLowerCase();
      if (n.contains(q) || q.contains(n) || l.loan.lender.toLowerCase().contains(q)) return l;
    }
    return all.length == 1 ? all.first : null;
  }

  ToolResult get _noLoan => ToolResult({
        'error': 'No such loan.',
        'known_loans': [for (final l in store.loans) l.loan.name]
      });

  static final _namedMonth = RegExp(
      r'\b(?:(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\.?,?\s+)?(20\d\d)\b',
      caseSensitive: false);

  /// The month the question itself names, the end of a bare year. The model
  /// sometimes asks for today's balances and passes them off as that month's.
  DateTime? get _askedMonth {
    final m = _namedMonth.firstMatch(question);
    if (m == null) return null;
    const names = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
    final month = m[1] == null ? 12 : names.indexOf(m[1]!.toLowerCase()) + 1;
    return dateOf(int.parse(m[2]!), month, 1);
  }

  int _pendingAt(LoanView l, DateTime end) {
    final rows = l.schedule.rows.where((r) => !r.due.isAfter(end));
    return rows.isEmpty ? l.loan.principal : rows.last.closing;
  }

  String _balanceLine(LoanView l, DateTime end) =>
      'At the end of ${Fmt.month(end)}, ${Fmt.money(_pendingAt(l, end))} '
      '${end.isAfter(store.now) ? 'will be' : 'was'} pending on ${l.loan.name}.';

  ToolResult _loansToday() {
    final asked = _askedMonth;
    return asked == null || asked == store.now.monthStart || store.loans.isEmpty
        ? _loansNow()
        : _balanceOn({'month': Fmt.iso(asked)});
  }

  /// The loans the question names, or all of them.
  List<LoanView> get _asked {
    final q = question.toLowerCase();
    final named = [
      for (final l in store.loans)
        if (q.contains(l.loan.name.toLowerCase())) l
    ];
    if (named.isNotEmpty) return named;
    final typed = [
      for (final l in store.loans)
        if (q.contains(AppStrings.loanCategory(l.loan.category).toLowerCase())) l
    ];
    return typed.isEmpty ? store.loans : typed;
  }

  ToolResult _loansNow() {
    final asked = _asked, all = asked.length == store.loans.length;
    return ToolResult({
        'loans': [for (final l in asked) _loan(l)],
        if (all) 'total_pending': Fmt.money(store.totalOwed),
      }, blocks: [
        for (final l in asked)
          if (l.forecast case final f? when f.ends != null)
            FactsBlock(AppStrings.planFor(l.loan.name), [
              if (f.saved != null) (AppStrings.savesInterest, Fmt.money(f.saved!), true),
              (AppStrings.endsWith, Fmt.monthYear(f.ends!), false),
              if (f.before.payoff != null)
                (AppStrings.insteadOf, Fmt.monthYear(f.before.payoff!), false),
            ]),
        if (all && store.activeLoans.length > 1)
          BarsBlock(AppStrings.totalPending,
              [for (final l in _byBalance.where((l) => !l.schedule.closed)) (l.loan.name, l.schedule.outstanding)]),
      ], next: [
        if (store.activeLoans.isNotEmpty) ...[
          AppStrings.askExtra(Fmt.money(AppConstants.askMonthly)),
          AppStrings.askOnce(Fmt.money(AppConstants.askOnce)),
        ]
      ]);
  }

  /// Pending year by year until the loans end, as now and after a change.
  static LinesBlock _curve(int Function(DateTime) before, int Function(DateTime) after, DateTime first,
      DateTime end) {
    final years = (monthsBetween(first, end) / 12).ceil().clamp(1, 50);
    final dates = [for (var i = 0; i <= years; i++) addMonths(first, 12 * i - 1)];
    return LinesBlock(AppStrings.balanceCurve, [for (final d in dates) '${d.year}'], [
      (AppStrings.asNow, [for (final d in dates) before(d)]),
      (AppStrings.withPlan, [for (final d in dates) after(d)]),
    ]);
  }

  static final _choosing =
      RegExp(r'\b(which|split|both|between|all|each|divide|either)\b', caseSensitive: false);

  /// The model likes to pick the largest loan by itself, which is often the
  /// wrong one to pay first. One loan is planned alone only when asked for.
  bool get _oneLoanMeant =>
      question.isEmpty || (!_choosing.hasMatch(question) && _asked.length == 1);

  ToolResult _extra(Map<String, dynamic> a) {
    final amount = (_num(a['amount']) * 100).round();
    final named = _oneLoanMeant ? '${a['loan'] ?? ''}'.trim() : '';
    final all = store.activeLoans.where((l) => !l.schedule.neverEnds && l.schedule.next != null).toList()
      ..sort((x, y) => y.schedule.currentRate.compareTo(x.schedule.currentRate));
    if (all.isEmpty) return const ToolResult({'error': 'No active loan to plan for.'});
    if (amount <= 0) return const ToolResult({'error': 'The monthly amount must be above zero.'});
    final one = named.isEmpty ? null : _find(named);
    final loans = one == null || !all.contains(one) ? all : [one];
    ExtraPlan plan(List<LoanView> l, {bool together = false}) =>
        ExtraPlan.of([for (final x in l) x.terms], amount, store.now, together: together);
    final ways = <(String, List<LoanView>, ExtraPlan)>[
      for (final l in loans.take(AppConstants.planLoans))
        () {
          final order = [l, ...loans.where((x) => x != l)];
          return (loans.length == 1 ? l.loan.name : AppStrings.firstLoan(l.loan.name), order, plan(order));
        }(),
      if (loans.length > 1) (AppStrings.splitEqually, loans, plan(loans, together: true)),
    ];
    final (name, order, best) = ways.reduce((x, y) => y.$3.saved > x.$3.saved ? y : x);
    final money = Fmt.money(amount), year = best.afterMonths(12);
    final both = loans.length > 1;
    // Whole sentences: a small model repeats these correctly, but mixes up
    // bare figures.
    String at(int years) {
      final d = best.afterMonths(12 * years);
      return 'After $years ${years == 1 ? 'year' : 'years'} (${Fmt.monthYear(d)}): extra paid '
          '${Fmt.money(best.paidBy(d))}. ${both ? 'Pending on all loans together' : 'Pending'} '
          '${Fmt.money(best.pendingAfter(d))} instead of ${Fmt.money(best.pendingBefore(d))}. '
          'Interest saved by then ${Fmt.money(best.savedBy(d))}.';
    }

    final first = order.first, firstEnds = best.after.first.payoff!;

    return ToolResult({
      'extra_every_month': money,
      'loans_now': [
        for (final l in loans)
          {
            'name': l.loan.name,
            'pending_today': Fmt.money(l.schedule.outstanding),
            'roi': Fmt.rate(l.schedule.currentRate),
            'emi': Fmt.money(l.schedule.next!.emi),
          }
      ],
      if (both) ...{
        'best_way': name == AppStrings.splitEqually
            ? 'Split $money equally between the loans every month.'
            : 'Put the whole $money on ${first.loan.name} every month and nothing extra on the other for now. '
                'It is repaid in ${Fmt.monthYear(firstEnds)}. Then pay ${Fmt.money(amount + first.schedule.next!.emi)} extra '
                'a month ($money plus the ${first.loan.name} EMI you no longer pay) on ${order[1].loan.name}.',
        if (first.schedule.currentRate > order[1].schedule.currentRate && name != AppStrings.splitEqually)
          'why': '${first.loan.name} charges ${Fmt.rate(first.schedule.currentRate)}, more than '
              '${Fmt.rate(order[1].schedule.currentRate)} on ${order[1].loan.name}, so every rupee paid there saves more.',
        'ways_compared_same_money_each_month': [
          for (final w in ways) '${w.$1}: saves ${Fmt.money(w.$3.saved)} interest in total${w.$3 == best ? ' (best)' : ''}'
        ],
      },
      'what_happens': [
        for (final n in AppConstants.planYears)
          if (best.endsBefore.isAfter(best.afterMonths(12 * n))) at(n),
        'In total: interest saved ${Fmt.money(best.saved)}.',
        for (final (i, l) in order.indexed)
          '${l.loan.name} ends ${Fmt.monthYear(best.after[i].payoff!)} instead of ${Fmt.monthYear(best.before[i].payoff!)}.',
      ],
      'note': 'EMIs stay the same. Ask the bank about prepayment charges first.',
    }, blocks: [
      FactsBlock(AppStrings.afterYear(money), [
        (AppStrings.extraPaid, Fmt.money(best.paidBy(year)), false),
        (AppStrings.pendingWithout, Fmt.money(best.pendingBefore(year)), false),
        (AppStrings.pendingWith, Fmt.money(best.pendingAfter(year)), false),
        (AppStrings.savedByThen, Fmt.money(best.savedBy(year)), true),
      ]),
      FactsBlock(AppStrings.inTheEnd, [
        (AppStrings.interestSaved, Fmt.money(best.saved), true),
        (AppStrings.payoff, Fmt.monthYear(best.endsAfter), false),
        (AppStrings.insteadOf, Fmt.monthYear(best.endsBefore), false),
      ]),
      _curve(best.pendingBefore, best.pendingAfter, best.afterMonths(1), best.endsBefore),
      if (ways.length > 1)
        BarsBlock(AppStrings.savedEachWay, [for (final w in ways) (w.$1, w.$3.saved)]),
    ], next: [
      AppStrings.askExtra(Fmt.money(amount * 2)),
      AppStrings.askOnce(Fmt.money(amount * 12)),
    ]);
  }

  ToolResult _month(DateTime m) {
    final s = store.summary(m);
    return ToolResult({
      'month': Fmt.month(m),
      'income': Fmt.money(s.income),
      'spending_without_emi': Fmt.money(s.spend),
      'loan_payments': Fmt.money(s.emi),
      'saved': Fmt.money(s.saved),
      if (s.savingRate != null) 'saved_share_of_income': Fmt.percent(s.savingRate!),
      if (store.savingTarget != null) 'monthly_saving_target': Fmt.money(store.savingTarget!),
      'categories': [
        for (final b in s.buckets)
          {
            'name': b.name,
            'spent': Fmt.money(b.amount),
            if (b.budget != null) 'budget': Fmt.money(b.budget!),
            if (b.budget != null && b.amount > b.budget!)
              'over_budget_by': Fmt.money(b.amount - b.budget!),
          }
      ],
      'alerts': [for (final i in store.insights) '${i.title}. ${i.body}'],
    }, blocks: [
      if (s.buckets.length > 1)
        BarsBlock(AppStrings.byCategory,
            [for (final b in s.buckets.take(AppConstants.chartBars)) (b.name, b.amount)]),
      if (s.income + s.out > 0)
        FactsBlock(Fmt.month(m), [
          (AppStrings.income, Fmt.money(s.income), false),
          (AppStrings.totalOut, Fmt.money(s.out), false),
          (s.saved < 0 ? AppStrings.short : AppStrings.savedLabel, Fmt.money(s.saved.abs()), s.saved > 0),
        ]),
    ], next: const [AppStrings.askCompare, AppStrings.askSafe]);
  }

  ToolResult _compare(Map<String, dynamic> a) {
    final n = (a['months'] == null ? 3 : _num(a['months']).toInt()).clamp(2, 12);
    return ToolResult({
      'months': [
        for (var i = 0; i < n; i++)
          () {
            final s = store.summary(addMonths(store.now.monthStart, -i));
            return {
              'month': Fmt.month(s.month),
              'income': Fmt.money(s.income),
              'spending_without_emi': Fmt.money(s.spend),
              'loan_payments': Fmt.money(s.emi),
              'saved': Fmt.money(s.saved),
              'top_categories': [
                for (final b in s.buckets.take(3)) '${b.name} ${Fmt.money(b.amount)}'
              ],
            };
          }()
      ]
    }, blocks: [
      MonthsBlock(AppStrings.inAndOut, [
        for (var i = n - 1; i >= 0; i--)
          () {
            final s = store.summary(addMonths(store.now.monthStart, -i));
            return (Fmt.monthShort(s.month), s.income, s.out);
          }()
      ]),
    ], next: const [AppStrings.askOverspent, AppStrings.askSafe]);
  }

  Map<String, dynamic> _loan(LoanView l) {
    final s = l.schedule, n = s.next, f = l.forecast;
    return {
      'name': l.loan.name,
      'lender': l.loan.lender,
      'type': AppStrings.loanCategory(l.loan.category),
      'pending_today': Fmt.money(s.outstanding),
      'roi': Fmt.rate(s.currentRate),
      if (n != null) 'next_emi': '${Fmt.money(n.emi)} due ${Fmt.day(n.due)}',
      if (n != null) 'pending_after_next_emi': Fmt.money(n.closing),
      'late_payments': s.overdue.isEmpty
          ? 'No EMI is overdue'
          : 'Number of EMIs overdue: ${s.overdue.length}',
      'how_long_is_left': '${s.remainingCount} more monthly EMIs without extra payments',
      'interest_still_to_pay':
          '${Fmt.money(s.interestAhead)}${f?.saved == null ? '' : ' without the planned extra payments, or ${Fmt.money(s.interestAhead - f!.saved!)} with them'}',
      'ends':
          '${s.payoff == null ? 'never at this EMI' : Fmt.monthYear(s.payoff!)}${f?.ends == null ? '' : ' without the planned extra payments, or ${Fmt.monthYear(f!.ends!)} with them'}',
      if (f != null)
        'planned_extra_payments': [
          l.openPrepays
              .map((p) => AppStrings.repeatLine(Fmt.money(l.prepayAmount(p)), p.everyMonths))
              .join(' and '),
          ' on top of the EMI.',
          if (f.saved != null) ' Keeping this up saves ${Fmt.money(f.saved!)} interest.',
          ' Tell the user both dates. This is already set up, so never offer it as a tip.',
        ].join(),
    };
  }

  ToolResult _balanceOn(Map<String, dynamic> a) {
    final l = _find(a['loan']);
    if (l == null) return _noLoan;
    final end = _parseMonth(a['month']).monthEnd;
    final pending = _pendingAt(l, end);
    final others = _byBalance.where((x) => x != l && !x.schedule.neverEnds);
    final years = l.schedule.years;
    return ToolResult({
      'loan': l.loan.name,
      'answer': _balanceLine(l, end),
      if (others.isNotEmpty) 'other_loans': [for (final x in others) _balanceLine(x, end)],
      'month': Fmt.month(end),
      'pending': Fmt.money(pending),
      'pending_today': Fmt.money(l.schedule.outstanding),
      'roi': Fmt.rate(l.schedule.currentRate),
      if (end.isAfter(store.now)) ...{
        'repaid_between_now_and_then': Fmt.money(l.schedule.outstanding - pending),
        'interest_paid_between_now_and_then': Fmt.money(interestUntil(l.schedule, end)),
      },
      'loan_ends':
          l.schedule.payoff == null ? 'never at this EMI' : Fmt.monthYear(l.schedule.payoff!),
      'includes_forecast': end.isAfter(store.now),
    }, blocks: [
      if (years.length > 1)
        LinesBlock(AppStrings.balanceCurve, [
          for (final y in years) '$y'
        ], [
          (l.loan.name, [for (final y in years) l.schedule.forYear(y).last.closing])
        ]),
    ], next: [
      AppStrings.askExtra(Fmt.money(AppConstants.askMonthly)),
      AppStrings.askOnce(Fmt.money(AppConstants.askOnce)),
    ]);
  }

  LoanSchedule _after(LoanView l, LoanEventInput e) =>
      LoanEngine.build(l.terms.withEvent(e), store.now);

  /// Before and after, one year on and over the whole loan.
  List<ReplyBlock> _change(LoanView l, LoanSchedule after) {
    final before = l.schedule, next = before.next;
    if (next == null || before.neverEnds || after.neverEnds) return const [];
    final year = addMonths(next.due, 11);
    final all = before.interestAhead - after.interestAhead;
    final soon = interestUntil(before, year) - interestUntil(after, year);
    return [
      FactsBlock(AppStrings.afterOneYear, [
        (AppStrings.pendingWithout, Fmt.money(balanceAfter(before, year)), false),
        (AppStrings.pendingWith, Fmt.money(balanceAfter(after, year)), false),
        (soon < 0 ? AppStrings.extraInterest : AppStrings.savedByThen, Fmt.money(soon.abs()), soon > 0),
      ]),
      FactsBlock(AppStrings.inTheEnd, [
        (all < 0 ? AppStrings.extraInterest : AppStrings.interestSaved, Fmt.money(all.abs()), all > 0),
        (AppStrings.payoff, Fmt.monthYear(after.payoff!), false),
        (AppStrings.insteadOf, Fmt.monthYear(before.payoff!), false),
      ]),
      _curve((d) => balanceAfter(before, d), (d) => balanceAfter(after, d), next.due,
          before.payoff!.isAfter(after.payoff!) ? before.payoff! : after.payoff!),
    ];
  }

  /// Whole sentences, so a small model cannot swap a saving for a cost or one
  /// year for the whole loan.
  List<String> _outcome(LoanView l, LoanEventInput e) {
    final before = l.schedule, after = _after(l, e), next = before.next;
    int emi(LoanSchedule s) => s.rows
        .firstWhere((r) => r.due.isAfter(store.now), orElse: () => s.rows.last)
        .emi;
    final was = Fmt.money(emi(before)), now = Fmt.money(emi(after));
    if (after.neverEnds) return ['At an EMI of $now the loan would never end.'];
    final out = [now == was ? 'EMI stays $now.' : 'EMI becomes $now instead of $was.'];
    if (before.neverEnds || next == null) {
      return out..add('The loan ends ${Fmt.monthYear(after.payoff!)}.');
    }
    final year = addMonths(next.due, 11);
    final diff = before.interestAhead - after.interestAhead;
    final ends = Fmt.monthYear(after.payoff!), ended = Fmt.monthYear(before.payoff!);
    return out
      ..add(ends == ended ? 'The loan still ends $ends.' : 'The loan ends $ends instead of $ended.')
      ..add('After 1 year (${Fmt.monthYear(year)}) pending is ${Fmt.money(balanceAfter(after, year))} '
          'instead of ${Fmt.money(balanceAfter(before, year))}.')
      ..add(diff >= 0
          ? 'Over the whole loan, not one year, this saves ${Fmt.money(diff)} interest.'
          : 'Over the whole loan this costs ${Fmt.money(-diff)} MORE interest. Nothing is saved.');
  }

  ToolResult _prepay(Map<String, dynamic> a) {
    final l = _find(a['loan']);
    if (l == null) return _noLoan;
    final amount = (_num(a['amount']) * 100).round();
    if (amount <= 0 || amount >= l.schedule.outstanding) {
      return ToolResult({'error': 'Amount must be between zero and ${Fmt.money(l.schedule.outstanding)}.'});
    }
    LoanEventInput e(EmiEffect x) => LoanEventInput(
        type: LoanEventType.prepayment, date: store.now, amount: amount, effect: x);
    return ToolResult({
      'loan': l.loan.name,
      'prepaid': Fmt.money(amount),
      'now': _loan(l),
      'if_emi_stays_and_tenure_drops': _outcome(l, e(EmiEffect.changeTenure)),
      'if_tenure_stays_and_emi_drops': _outcome(l, e(EmiEffect.changeEmi)),
    }, blocks: _change(l, _after(l, e(EmiEffect.changeTenure))), next: [
      AppStrings.askOnce(Fmt.money(amount * 2)),
      AppStrings.askExtra(Fmt.money(AppConstants.askMonthly)),
    ]);
  }

  ToolResult _rate(Map<String, dynamic> a) {
    final l = _find(a['loan']);
    if (l == null) return _noLoan;
    LoanEventInput e(EmiEffect x) => LoanEventInput(
        type: LoanEventType.rateChange,
        date: store.now,
        rate: _num(a['new_rate']).toDouble(),
        effect: x);
    return ToolResult({
      'loan': l.loan.name,
      'now': _loan(l),
      'if_tenure_changes': _outcome(l, e(EmiEffect.changeTenure)),
      'if_emi_changes': _outcome(l, e(EmiEffect.changeEmi)),
    }, blocks: _change(l, _after(l, e(EmiEffect.changeTenure))), next: [
      AppStrings.askExtra(Fmt.money(AppConstants.askMonthly)),
      AppStrings.askOnce(Fmt.money(AppConstants.askOnce)),
    ]);
  }

  ToolResult _switch(Map<String, dynamic> a) {
    final l = _find(a['loan']);
    if (l == null) return _noLoan;
    if (a['new_rate'] == null) {
      return const ToolResult({'error': 'Ask the user which new ROI they are offered.'});
    }
    if (!LoanSwitch.fits(l.terms, l.schedule)) {
      return const ToolResult({'error': AppStrings.switchNoFit});
    }
    final rate = _num(a['new_rate']).toDouble();
    final charges = a['charges'] == null ? 0 : (_num(a['charges']) * 100).round();
    final s = LoanSwitch.of(l.terms, l.schedule, store.now, rate: rate, charges: charges);
    final months = s.monthsToRecover, end = s.after.payoff;
    return ToolResult({
      'loan': l.loan.name,
      'answer': s.worthIt
          ? AppStrings.switchYes(l.loan.name, Fmt.rate(rate), Fmt.money(s.net))
          : AppStrings.switchNo(l.loan.name, Fmt.rate(rate)),
      'what_happens': [
        'ROI goes from ${Fmt.rate(l.schedule.currentRate)} to ${Fmt.rate(rate)}.',
        if (s.after.neverEnds)
          'At the same EMI the loan would never end.'
        else ...[
          s.interestSaved >= 0
              ? 'Interest saved over the whole loan is ${Fmt.money(s.interestSaved)}, before charges.'
              : 'The loan costs ${Fmt.money(-s.interestSaved)} MORE interest.',
          if (charges > 0) 'Charges are ${Fmt.money(charges)}.',
          if (months != null && charges > 0) 'The charges are recovered after ${Fmt.months(months)}.',
          'With the same EMI the loan ends ${Fmt.monthYear(end!)} instead of ${Fmt.monthYear(s.before.payoff!)}.',
        ],
      ],
      if (charges == 0) 'note': 'No charges were given, so none are counted. The user can enter them under Loans, Loan switch check.',
    }, blocks: [
      if (!s.after.neverEnds) ...[
        FactsBlock(AppStrings.inTheEnd, [
          if (charges > 0) (AppStrings.switchCharges, Fmt.money(charges), false),
          (s.net < 0 ? AppStrings.switchCosts : AppStrings.switchNet, Fmt.money(s.net.abs()), s.net > 0),
          (AppStrings.payoff, Fmt.monthYear(end!), false),
          (AppStrings.insteadOf, Fmt.monthYear(s.before.payoff!), false),
        ]),
        switchCurve(s),
      ],
    ], next: [
      AppStrings.askOnce(Fmt.money(AppConstants.askOnce)),
      AppStrings.askExtra(Fmt.money(AppConstants.askMonthly)),
    ]);
  }

  static LinesBlock switchCurve(LoanSwitch s) {
    final a = s.before.payoff!, b = s.after.payoff!;
    return _curve((d) => balanceAfter(s.before, d), (d) => balanceAfter(s.after, d),
        s.before.next!.due, a.isAfter(b) ? a : b);
  }

  Map<String, dynamic> _dues() {
    final s = store.guiltFree;
    return {
      if (s == null)
        'safe_to_spend': store.splitRules.isEmpty
            ? 'Unknown until the user sets their income rules in Settings'
            : 'Unknown until income is added for this month',
      if (s != null) ...{
        s.amount < 0 ? 'overspent_by' : 'safe_to_spend_this_month': Fmt.money(s.amount.abs()),
        'how_it_is_worked_out':
            'The share of income no rule claims, less spending and dues outside the rules and '
                'anything a rule went over by that no other rule pays for.',
        'safe_to_spend_per_day': Fmt.money(s.perDay),
        'income_rules': [
          for (final u in s.uses)
            {
              'name': u.rule.name,
              'share': '${Fmt.rate(u.rule.percent)}, ${Fmt.money(u.share)}',
              if (!u.rule.keptAside) 'spent_or_due': Fmt.money(u.used),
              if (u.over > 0) 'over_by': Fmt.money(u.over),
            }
        ],
      },
      'emis_still_due_this_month': Fmt.money(store.emisDue),
      'repeating_bills_still_due_this_month':
          Fmt.money(store.billsDue.values.fold(0, (s, v) => s + v)),
      'repeating_bills': [
        for (final r in store.recurrings.where((r) => r.kind == EntryKind.expense))
          '${store.billName(r)}: ${r.varies ? 'about ' : ''}${Fmt.money(store.estimate(r))}, '
              '${AppStrings.every(r.everyMonths).toLowerCase()}, next ${Fmt.day(r.nextDate)}'
      ],
      if (store.expected.isNotEmpty)
        'income_expected_but_not_received_or_counted': [
          for (final e in store.expected)
            '${store.expectedName(e)} ${Fmt.money(e.amount)} on ${Fmt.day(e.date)}'
        ],
      'credit_cards': [
        for (final c in store.cards)
          {
            'name': c.card.name,
            'owed_in_total': Fmt.money(c.bill.owed),
            if (c.bill.toPay > 0) 'bill': '${Fmt.money(c.bill.toPay)} due ${Fmt.day(c.bill.dueOn)}',
          }
      ],
      'people': [
        for (final i in store.ious.where((i) => !i.settled))
          i.iou.kind == IouKind.lent
              ? '${i.iou.person} owes the user ${Fmt.money(i.left)}'
              : 'The user owes ${i.iou.person} ${Fmt.money(i.left)}'
      ],
    };
  }

  Map<String, dynamic> _assets() => {
        'assets': [
          for (final a in store.assets)
            {
              'name': a.name,
              'type': AppStrings.assetType(a.type),
              'value': Fmt.money(a.value),
              'yearly_growth': Fmt.rate(a.growth),
              'forecast': {
                for (final y in projectAsset(a.value, a.growth, a.valuedOn, 3))
                  Fmt.monthYear(y.date): Fmt.money(y.value)
              },
            }
        ],
        'total_assets': Fmt.money(store.totalAssets),
        'total_loans': Fmt.money(store.totalOwed),
        if (store.lentOut > 0) 'lent_to_people': Fmt.money(store.lentOut),
        if (store.cardsOwed + store.borrowed != 0)
          'cards_and_borrowed': Fmt.money(store.cardsOwed + store.borrowed),
        'net_worth': Fmt.money(store.netWorth),
      };
}
