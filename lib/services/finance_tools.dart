import '../controllers/finance_store.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../domain/asset_projection.dart';
import '../domain/enums.dart';
import '../domain/loan_engine.dart';

class ToolSpec {
  const ToolSpec(this.name, this.description, this.properties, this.run);
  final String name;
  final String description;
  final Map<String, dynamic> properties;
  final Map<String, dynamic> Function(Map<String, dynamic> args) run;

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
        (_) => {'loans': [for (final l in store.loans) _loan(l)], 'total_pending': Fmt.money(store.totalOwed)}),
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
        'simulate_prepayment',
        'What happens if the user prepays an amount on a loan today.',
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
        'safe_to_spend_and_dues',
        'What can still be spent this month, unpaid credit card bills, repeating bills coming up, and money lent to or borrowed from people.',
        {},
        (_) => _dues()),
    ToolSpec('assets', 'Property and investments, their growth forecast, and net worth.', {},
        (_) => _assets()),
  ];

  Map<String, dynamic> call(String name, Map<String, dynamic> args) {
    for (final s in specs) {
      if (s.name == name) {
        try {
          return s.run(args);
        } catch (_) {
          return {'error': 'Could not read those arguments.'};
        }
      }
    }
    return {'error': 'Unknown tool.'};
  }

  String get instructions => '''
You are the assistant inside FinTrack, a private offline finance app. Today is ${Fmt.iso(store.now)}. Currency is Indian rupees.
Call a tool to get figures before answering anything about the user's money. Copy figures from the tool result exactly. Never calculate, estimate or invent a figure.
${_loanLine}For a balance in any named month or year call loan_balance_in_month yourself. Never mention tools to the user. A figure from one date is never the answer for another date. If a tool result does not hold the answer, say what the user should add in the app.
Reply in plain words, under 120 words, no tables. Point out the most useful thing you see, such as a category that grew or a cheaper loan choice.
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

  Map<String, dynamic> get _noLoan => {
        'error': 'No such loan.',
        'known_loans': [for (final l in store.loans) l.loan.name]
      };

  Map<String, dynamic> _month(DateTime m) {
    final s = store.summary(m);
    return {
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
    };
  }

  Map<String, dynamic> _compare(Map<String, dynamic> a) {
    final n = (a['months'] == null ? 3 : _num(a['months']).toInt()).clamp(2, 12);
    return {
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
    };
  }

  Map<String, dynamic> _loan(LoanView l) {
    final s = l.schedule, n = s.next;
    return {
      'name': l.loan.name,
      'lender': l.loan.lender,
      'type': AppStrings.loanCategory(l.loan.category),
      'pending_today': Fmt.money(s.outstanding),
      'roi': Fmt.rate(s.currentRate),
      if (n != null) 'next_emi': '${Fmt.money(n.emi)} due ${Fmt.day(n.due)}',
      if (n != null) 'pending_after_next_emi': Fmt.money(n.closing),
      'overdue_emis': s.overdue.length,
      'emis_left': s.remainingCount,
      'interest_still_to_pay': Fmt.money(s.interestAhead),
      'ends': s.payoff == null ? 'never at this EMI' : Fmt.monthYear(s.payoff!),
    };
  }

  Map<String, dynamic> _balanceOn(Map<String, dynamic> a) {
    final l = _find(a['loan']);
    if (l == null) return _noLoan;
    final end = _parseMonth(a['month']).monthEnd;
    final rows = l.schedule.rows.where((r) => !r.due.isAfter(end));
    return {
      'loan': l.loan.name,
      'month': Fmt.month(end),
      'pending': Fmt.money(rows.isEmpty ? l.loan.principal : rows.last.closing),
      'includes_forecast': end.isAfter(store.now),
    };
  }

  Map<String, dynamic> _outcome(LoanView l, LoanEventInput e) {
    final before = l.schedule, after = LoanEngine.build(l.terms.withEvent(e), store.now);
    final diff = before.interestAhead - after.interestAhead;
    return {
      'new_emi': Fmt.money(after.rows
          .firstWhere((r) => r.due.isAfter(store.now), orElse: () => after.rows.last)
          .emi),
      'ends': after.payoff == null ? 'never at this EMI' : Fmt.monthYear(after.payoff!),
      'emis_left': after.remainingCount,
      if (!after.neverEnds) diff >= 0 ? 'interest_saved' : 'extra_interest': Fmt.money(diff.abs()),
    };
  }

  Map<String, dynamic> _prepay(Map<String, dynamic> a) {
    final l = _find(a['loan']);
    if (l == null) return _noLoan;
    final amount = (_num(a['amount']) * 100).round();
    if (amount <= 0 || amount >= l.schedule.outstanding) {
      return {'error': 'Amount must be between zero and ${Fmt.money(l.schedule.outstanding)}.'};
    }
    LoanEventInput e(EmiEffect x) => LoanEventInput(
        type: LoanEventType.prepayment, date: store.now, amount: amount, effect: x);
    return {
      'loan': l.loan.name,
      'prepaid': Fmt.money(amount),
      'now': _loan(l),
      'if_emi_stays_and_tenure_drops': _outcome(l, e(EmiEffect.changeTenure)),
      'if_tenure_stays_and_emi_drops': _outcome(l, e(EmiEffect.changeEmi)),
    };
  }

  Map<String, dynamic> _rate(Map<String, dynamic> a) {
    final l = _find(a['loan']);
    if (l == null) return _noLoan;
    LoanEventInput e(EmiEffect x) => LoanEventInput(
        type: LoanEventType.rateChange,
        date: store.now,
        rate: _num(a['new_rate']).toDouble(),
        effect: x);
    return {
      'loan': l.loan.name,
      'now': _loan(l),
      'if_tenure_changes': _outcome(l, e(EmiEffect.changeTenure)),
      'if_emi_changes': _outcome(l, e(EmiEffect.changeEmi)),
    };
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
