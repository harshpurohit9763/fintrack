import 'dart:convert';

import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';

class FamilyLoan {
  const FamilyLoan(
      {required this.name,
      required this.lender,
      required this.principal,
      required this.start,
      required this.left,
      required this.rate,
      this.emi = 0,
      this.due,
      this.ends});
  final String name, lender;
  final int principal, left, emi;
  final DateTime start;
  final double rate;
  final DateTime? due, ends;

  /// The same loan entered by two people: the lender, the amount and the
  /// start tell, as people name it differently.
  bool sameAs(FamilyLoan o) =>
      principal == o.principal &&
      monthsBetween(start.monthStart, o.start.monthStart) == 0 &&
      (_key(lender) == _key(o.lender) ||
          _key(lender).contains(_key(o.lender)) ||
          _key(o.lender).contains(_key(lender)));
  static String _key(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\b(bank|ltd|limited|the)\b|[^\p{L}\p{N}]', unicode: true), '');
}

/// Totals one person shares. Never single entries, papers or chats.
class FamilyShare {
  const FamilyShare({
    required this.source,
    required this.person,
    required this.madeOn,
    this.loans = const [],
    this.months = const {},
    this.owned,
    this.otherDebt,
  });
  final String source, person;
  final DateTime madeOn;
  final List<FamilyLoan> loans;

  /// Income and everything paid out, by "2026-04".
  final Map<String, (int, int)> months;

  /// Null when the person kept it out of the file.
  final int? owned, otherDebt;

  static String monthKey(DateTime d) => Fmt.iso(d).substring(0, 7);

  factory FamilyShare.of(FinanceStore s,
          {required String source, required String person, required Set<FamilyPart> parts}) =>
      FamilyShare(
        source: source,
        person: person,
        madeOn: s.now,
        loans: [
          if (parts.contains(FamilyPart.loans))
            for (final l in s.activeLoans)
              FamilyLoan(
                  name: l.loan.name,
                  lender: l.loan.lender,
                  principal: l.loan.principal,
                  start: l.loan.startDate,
                  left: l.schedule.outstanding,
                  rate: l.schedule.currentRate,
                  emi: l.schedule.next?.emi ?? 0,
                  due: l.schedule.next?.due,
                  ends: l.schedule.payoff)
        ],
        months: {
          if (parts.contains(FamilyPart.months))
            for (final m in s.months.take(AppConstants.familyMonths))
              if (s.summary(m) case final x) monthKey(m): (x.income, x.out)
        },
        owned: parts.contains(FamilyPart.worth) ? s.totalOwned : null,
        otherDebt: parts.contains(FamilyPart.worth) ? s.cardsOwed + s.borrowed : null,
      );

  String encode() => jsonEncode({
        'family': 1,
        'source': source,
        'person': person,
        'madeOn': Fmt.iso(madeOn),
        'loans': [
          for (final l in loans)
            {
              'name': l.name,
              'lender': l.lender,
              'principal': l.principal,
              'start': Fmt.iso(l.start),
              'left': l.left,
              'rate': l.rate,
              'emi': l.emi,
              if (l.due case final d?) 'due': Fmt.iso(d),
              if (l.ends case final d?) 'ends': Fmt.iso(d),
            }
        ],
        'months': {for (final m in months.entries) m.key: [m.value.$1, m.value.$2]},
        'owned': ?owned,
        'otherDebt': ?otherDebt,
      });

  /// Throws when the text is anything else.
  factory FamilyShare.decode(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    if (j['family'] != 1) throw const FormatException('Not a family file');
    DateTime? day(Object? s) => s == null ? null : DateTime.parse('${s}T00:00:00Z');
    return FamilyShare(
      source: j['source'] as String,
      person: j['person'] as String,
      madeOn: day(j['madeOn'])!,
      loans: [
        for (final l in (j['loans'] as List).cast<Map<String, dynamic>>())
          FamilyLoan(
              name: l['name'] as String,
              lender: l['lender'] as String,
              principal: l['principal'] as int,
              start: day(l['start'])!,
              left: l['left'] as int,
              rate: (l['rate'] as num).toDouble(),
              emi: l['emi'] as int,
              due: day(l['due']),
              ends: day(l['ends']))
      ],
      months: {
        for (final m in (j['months'] as Map<String, dynamic>).entries)
          m.key: ((m.value as List)[0] as int, (m.value as List)[1] as int)
      },
      owned: j['owned'] as int?,
      otherDebt: j['otherDebt'] as int?,
    );
  }
}

/// The home's money, everyone's together. Loans two people hold are one loan.
class Household {
  Household(this.people) {
    for (final p in people) {
      for (final l in p.loans) {
        final at = loans.indexWhere((x) => !x.$2.contains(p.person) && x.$1.sameAs(l));
        if (at < 0) {
          loans.add((l, [p.person]));
        } else {
          // The newer file knows best what is left: people come newest first.
          loans[at].$2.add(p.person);
        }
      }
    }
  }

  factory Household.of(FinanceStore s, {required String me}) => Household([
        FamilyShare.of(s, source: '', person: me, parts: FamilyPart.values.toSet()),
        ...[for (final f in s.family) FamilyShare.decode(f.data)]
          ..sort((a, b) => b.madeOn.compareTo(a.madeOn)),
      ]);

  final List<FamilyShare> people;
  final loans = <(FamilyLoan, List<String>)>[];

  int get loansLeft => loans.fold(0, (s, l) => s + l.$1.left);
  int get emis => loans.fold(0, (s, l) => s + l.$1.emi);
  int get owned => people.fold(0, (s, p) => s + (p.owned ?? 0));
  int get debt => loansLeft + people.fold(0, (s, p) => s + (p.otherDebt ?? 0));
  int get worth => owned - debt;

  (int, int) month(DateTime m) {
    final k = FamilyShare.monthKey(m);
    return people.fold((0, 0), (s, p) {
      final x = p.months[k] ?? (0, 0);
      return (s.$1 + x.$1, s.$2 + x.$2);
    });
  }
}
