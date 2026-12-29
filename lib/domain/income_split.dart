import 'dart:convert';
import 'dart:math' as math;

/// A share of the month's income the user has promised to something.
/// With nothing linked to it, the whole share is simply kept aside.
class SplitRule {
  const SplitRule({
    required this.id,
    required this.name,
    required this.percent,
    this.emis = false,
    this.categories = const {},
    this.coverFrom,
  });
  final int id;
  final String name;
  final double percent;

  /// Loan EMIs and prepayments count under this rule.
  final bool emis;

  /// Expense categories that count under this rule.
  final Set<int> categories;

  /// The rule that pays when this one goes over. Null is guilt-free money.
  final int? coverFrom;

  bool get keptAside => !emis && categories.isEmpty;

  SplitRule copyWith({double? percent, Set<int>? categories}) => SplitRule(
      id: id,
      name: name,
      percent: percent ?? this.percent,
      emis: emis,
      categories: categories ?? this.categories,
      coverFrom: coverFrom);

  /// Ids are used again, so a deleted rule must not stay named here.
  SplitRule forgetRule(int gone) => coverFrom != gone
      ? this
      : SplitRule(id: id, name: name, percent: percent, emis: emis, categories: categories);

  SplitRule moveCategory(int from, int? to) => !categories.contains(from)
      ? this
      : copyWith(categories: {...categories.where((c) => c != from), ?to});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'percent': percent,
        'emis': emis,
        'categories': categories.toList(),
        'coverFrom': ?coverFrom,
      };

  static String encode(List<SplitRule> rules) => jsonEncode([for (final r in rules) r.toJson()]);

  static List<SplitRule> decode(String? s) {
    if (s == null || s.isEmpty) return const [];
    return [
      for (final m in jsonDecode(s) as List)
        SplitRule(
          id: m['id'] as int,
          name: m['name'] as String,
          percent: (m['percent'] as num).toDouble(),
          emis: m['emis'] as bool,
          categories: {...(m['categories'] as List).cast<int>()},
          coverFrom: m['coverFrom'] as int?,
        ),
    ];
  }

  static double total(Iterable<SplitRule> rules) => rules.fold(0, (s, r) => s + r.percent);
}

/// One rule against this month: [spent] has gone out, [due] still will.
class RuleUse {
  const RuleUse(this.rule, this.share, this.spent, this.due,
      {this.covered = 0, this.given = 0, this.coveredBy});
  final SplitRule rule;
  final int share, spent, due;

  /// [covered] of the overspend was paid by [coveredBy]; [given] went to
  /// other rules that had gone over.
  final int covered, given;
  final SplitRule? coveredBy;
  int get used => spent + due;
  int get over => math.max(0, used - share);
  int get left => math.max(0, share - used - given);

  /// What guilt-free money has to pay.
  int get shortfall => over - covered;
}

/// Guilt-free money: income no rule has claimed, less what was spent outside
/// the rules and what any rule has gone over by.
class IncomeSplit {
  const IncomeSplit({
    required this.income,
    required this.uses,
    required this.otherSpent,
    required this.otherDue,
    required this.days,
    this.toGoals = 0,
  });
  final int income;
  final List<RuleUse> uses;
  final int otherSpent, otherDue;

  /// Days left in the month, today included.
  final int days;

  /// Put into savings goals this month, below zero when more came out.
  final int toGoals;

  /// Goals are filled from the shares kept aside first. Only what is more
  /// than those comes out of guilt-free money. Money taken out is free again.
  int get goalsOver => toGoals < 0
      ? toGoals
      : math.max(0, toGoals - uses.where((u) => u.rule.keptAside).fold(0, (s, u) => s + u.left));

  int get share => income - uses.fold(0, (s, u) => s + u.share);
  int get over => uses.fold(0, (s, u) => s + u.shortfall);
  int get amount => share - otherSpent - otherDue - over - goalsOver;
  int get perDay => amount <= 0 ? 0 : amount ~/ days;

  /// [spent] and [due] are by category; EMIs are given apart.
  factory IncomeSplit.of({
    required List<SplitRule> rules,
    required int income,
    required Map<int, int> spent,
    required Map<int, int> due,
    required int emiSpent,
    required int emiDue,
    required int days,
    int toGoals = 0,
  }) {
    int sum(Map<int, int> m, bool Function(int) test) =>
        m.entries.where((e) => test(e.key)).fold(0, (s, e) => s + e.value);
    final covered = {for (final r in rules) ...r.categories};
    final emis = rules.any((r) => r.emis);
    return IncomeSplit(
      income: income,
      uses: _cover([
        for (final r in rules)
          RuleUse(
            r,
            (income * r.percent / 100).round(),
            sum(spent, r.categories.contains) + (r.emis ? emiSpent : 0),
            sum(due, r.categories.contains) + (r.emis ? emiDue : 0),
          ),
      ]),
      otherSpent: sum(spent, (c) => !covered.contains(c)) + (emis ? 0 : emiSpent),
      otherDue: sum(due, (c) => !covered.contains(c)) + (emis ? 0 : emiDue),
      days: days,
      toGoals: toGoals,
    );
  }

  /// Lets each rule that went over draw on the one chosen for it, as far as
  /// that rule has money left. The rest falls on guilt-free money.
  static List<RuleUse> _cover(List<RuleUse> uses) {
    final given = <int, int>{}, covered = <int, int>{};
    final byId = {for (final u in uses) u.rule.id: u};
    for (final u in uses) {
      final from = u.rule.coverFrom == u.rule.id ? null : byId[u.rule.coverFrom];
      if (u.over == 0 || from == null) continue;
      final take = math.min(u.over, from.left - (given[from.rule.id] ?? 0));
      if (take <= 0) continue;
      given[from.rule.id] = (given[from.rule.id] ?? 0) + take;
      covered[u.rule.id] = take;
    }
    return [
      for (final u in uses)
        RuleUse(u.rule, u.share, u.spent, u.due,
            covered: covered[u.rule.id] ?? 0,
            given: given[u.rule.id] ?? 0,
            coveredBy: covered.containsKey(u.rule.id) ? byId[u.rule.coverFrom]!.rule : null),
    ];
  }
}
