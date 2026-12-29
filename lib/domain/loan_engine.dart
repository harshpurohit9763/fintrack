import 'dart:math' as math;

import '../core/constants/app_constants.dart';
import '../core/utils/dates.dart';
import 'enums.dart';

class LoanEventInput {
  const LoanEventInput({
    required this.type,
    required this.date,
    this.amount = 0,
    this.rate = 0,
    this.effect = EmiEffect.changeTenure,
    this.newEmi,
  });

  final LoanEventType type;
  final DateTime date;

  /// Paise. Prepaid amount, or the lender's balance for a correction.
  final int amount;
  final double rate;
  final EmiEffect effect;
  final int? newEmi;
}

class PaymentInput {
  const PaymentInput({this.paidOn, this.amount});

  /// Null means on the due date.
  final DateTime? paidOn;

  /// Null means exactly the EMI due, so it follows a backdated rate change.
  final int? amount;
}

class LoanTerms {
  const LoanTerms({
    required this.principal,
    required this.rate,
    required this.start,
    required this.firstEmi,
    required this.tenure,
    this.emiOverride,
    this.method = InterestMethod.reducing,
    this.rest = InterestRest.monthly,
    this.events = const [],
    this.payments = const {},
  });

  final int principal;
  final double rate;
  final DateTime start;
  final DateTime firstEmi;
  final int tenure;
  final int? emiOverride;
  final InterestMethod method;
  final InterestRest rest;
  final List<LoanEventInput> events;
  final Map<int, PaymentInput> payments;

  LoanTerms withEvent(LoanEventInput e) => withEvents([e]);

  LoanTerms withEvents(List<LoanEventInput> more) => LoanTerms(
        principal: principal,
        rate: rate,
        start: start,
        firstEmi: firstEmi,
        tenure: tenure,
        emiOverride: emiOverride,
        method: method,
        rest: rest,
        events: [...events, ...more],
        payments: payments,
      );
}

class Instalment {
  const Instalment({
    required this.number,
    required this.due,
    required this.opening,
    required this.interest,
    required this.emi,
    required this.amount,
    required this.closing,
    required this.rate,
    required this.status,
    required this.revision,
    required this.credits,
    this.paidOn,
  });

  final int number;
  final DateTime due;
  final int opening;
  final int interest;

  /// The EMI due for this row.
  final int emi;

  /// What was paid, or will be if it is still ahead. Zero when overdue.
  final int amount;
  final int closing;
  final double rate;
  final EmiStatus status;

  /// Counts how many times the EMI has been revised before this row.
  final int revision;

  /// Prepayments and late EMIs credited since the previous due date.
  final int credits;
  final DateTime? paidOn;

  int get principal => amount - interest;
  bool get isPaid => status == EmiStatus.paid || status == EmiStatus.paidLate;
}

class YearTotals {
  const YearTotals(this.paid, this.interest, this.principal, this.closing);
  final int paid;
  final int interest;
  final int principal;
  final int closing;
}

class LoanSchedule {
  const LoanSchedule({
    required this.rows,
    required this.outstanding,
    required this.currentRate,
    required this.neverEnds,
    required this.latestRevision,
    required this.preEmiInterest,
  });

  final List<Instalment> rows;

  /// Principal pending as of today.
  final int outstanding;
  final double currentRate;

  /// The EMI does not cover the interest, so the loan would keep growing.
  final bool neverEnds;
  final int latestRevision;

  /// Interest between disbursal and one month before the first EMI. Lenders
  /// collect it separately, so it is reported and never added to the balance.
  final int preEmiInterest;

  Instalment? get next {
    for (final r in rows) {
      if (r.status == EmiStatus.pending) return r;
    }
    return null;
  }

  List<Instalment> get overdue =>
      rows.where((r) => r.status == EmiStatus.overdue).toList();

  bool get closed => outstanding <= 0;
  int get paidCount => rows.where((r) => r.isPaid).length;
  int get remainingCount => rows.where((r) => !r.isPaid).length;
  int get interestPaid =>
      rows.where((r) => r.isPaid).fold(0, (s, r) => s + math.min(r.interest, r.amount));
  int get interestAhead => rows
      .where((r) => r.status == EmiStatus.pending || r.status == EmiStatus.upcoming)
      .fold(0, (s, r) => s + r.interest);
  DateTime? get payoff => neverEnds || rows.isEmpty ? null : rows.last.due;
  List<int> get years => rows.map((r) => r.due.year).toSet().toList()..sort();
  List<Instalment> forYear(int y) => rows.where((r) => r.due.year == y).toList();

  YearTotals totals(int y) {
    final list = forYear(y);
    return YearTotals(
      list.fold(0, (s, r) => s + r.amount + r.credits),
      list.where((r) => r.amount > 0).fold(0, (s, r) => s + r.interest),
      list.where((r) => r.amount > 0).fold(0, (s, r) => s + r.principal + r.credits),
      list.isEmpty ? 0 : list.last.closing,
    );
  }

  EmiVintage vintage(Instalment r) => latestRevision == 0
      ? EmiVintage.unchanged
      : r.revision == latestRevision
          ? EmiVintage.current
          : EmiVintage.old;
}

class _Item {
  _Item(this.date, this.event, [this.credit = 0]);
  final DateTime date;
  final LoanEventInput? event;
  final int credit;
}

abstract final class LoanEngine {
  static const _max = AppConstants.maxInstalments;

  /// EMI in paise, rounded to the whole rupee as lenders do.
  static int emiFor(int balance, double rate, int months,
      {InterestMethod method = InterestMethod.reducing, int? flatBase}) {
    if (months <= 0) return balance;
    final r = rate / 1200;
    final double raw;
    if (method == InterestMethod.flat) {
      raw = balance / months + (flatBase ?? balance) * r;
    } else if (r == 0) {
      raw = balance / months;
    } else {
      final f = math.pow(1 + r, months);
      raw = balance * r * f / (f - 1);
    }
    return (raw / 100).round() * 100;
  }

  /// Instalments needed to clear [balance]; [_max] when it never clears.
  static int monthsFor(int balance, double rate, int emi,
      {InterestMethod method = InterestMethod.reducing, int? flatBase}) {
    final r = rate / 1200;
    final double n;
    if (method == InterestMethod.flat) {
      final p = emi - (flatBase ?? balance) * r;
      if (p <= 0) return _max;
      n = balance / p;
    } else if (r == 0) {
      if (emi <= 0) return _max;
      n = balance / emi;
    } else {
      final k = balance * r / emi;
      if (emi <= 0 || k >= 1) return _max;
      n = -math.log(1 - k) / math.log(1 + r);
    }
    // Whole-rupee EMIs leave a sliver that lenders fold into the last EMI.
    return math.min(_max, math.max(1, (n - AppConstants.tenureSliver).ceil()));
  }

  static LoanSchedule build(LoanTerms t, DateTime asOf) {
    final flat = t.method == InterestMethod.flat;
    final anchor = t.firstEmi.day;
    DateTime dueOf(int i) => addMonths(t.firstEmi, i - 1, anchorDay: anchor);

    var bal = t.principal;
    var base = t.principal;
    var rate = t.rate;
    int? target = t.tenure;
    int calc(int n) => emiFor(bal, rate, n, method: t.method, flatBase: base);
    int count(int emi) => monthsFor(bal, rate, emi, method: t.method, flatBase: base);
    var emi = t.emiOverride ?? calc(t.tenure);
    var revision = 0;
    var outstanding = bal;
    var currentRate = rate;
    var neverEnds = false;

    final queue = [for (final e in t.events) _Item(e.date, e)]
      ..sort((a, b) => a.date.compareTo(b.date));

    final monthBefore = dueOf(0);
    final preDays = daysBetween(t.start, monthBefore);
    final preEmi = preDays > 0 ? (t.principal * rate / 36500 * preDays).round() : 0;

    final rows = <Instalment>[];
    var pendingSeen = false;
    var cursor = t.start.isAfter(monthBefore) ? t.start : monthBefore;

    for (var i = 1; i <= _max && bal > 0; i++) {
      final due = dueOf(i);
      final fullDays = daysBetween(dueOf(i - 1), due);
      var accrued = 0.0;
      var credits = 0;

      void accrue(DateTime to) {
        final days = daysBetween(cursor, to);
        if (days <= 0) return;
        final on = flat ? base : bal;
        accrued += t.rest == InterestRest.daily
            ? on * rate / 36500 * days
            : on * rate / 1200 * days / fullDays;
        cursor = to;
      }

      while (queue.isNotEmpty && queue.first.date.isBefore(due)) {
        final item = queue.removeAt(0);
        accrue(item.date);
        final e = item.event;
        if (e == null) {
          final c = math.min(item.credit, bal);
          bal -= c;
          credits += c;
        } else {
          // Tenure is floating after a "change tenure" step, so pin what is
          // left under the old terms before recalculating the EMI.
          if (e.effect == EmiEffect.changeEmi && target == null) {
            target = i - 1 + count(emi);
          }
          switch (e.type) {
            case LoanEventType.rateChange:
              rate = e.rate;
              if (!e.date.isAfter(asOf)) currentRate = rate;
            case LoanEventType.prepayment:
              final c = math.min(e.amount, bal);
              bal -= c;
              credits += c;
              base = math.max(0, base - c);
            case LoanEventType.correction:
              bal = e.amount;
              target = null;
          }
          if (e.type != LoanEventType.correction && bal > 0) {
            final before = emi;
            switch (e.effect) {
              case EmiEffect.changeEmi:
                emi = calc(math.max(1, target! - (i - 1)));
              case EmiEffect.changeTenure:
                target = null;
              case EmiEffect.customEmi:
                emi = e.newEmi ?? emi;
                target = null;
            }
            if (emi != before) revision++;
          }
        }
        if (!item.date.isAfter(asOf)) outstanding = bal;
      }
      if (bal <= 0) break;

      final opening = bal;
      accrue(due);
      final interest = accrued.round();
      final owed = bal + interest;
      final last = target != null &&
          i >= target &&
          owed <= emi * AppConstants.finalInstalmentTolerance;
      final scheduled = last ? owed : math.min(emi, owed);
      final pay = t.payments[i];
      final past = due.isBefore(asOf);

      final EmiStatus status;
      var amount = scheduled;
      if (pay != null) {
        amount = math.min(pay.amount ?? scheduled, owed);
        final on = pay.paidOn ?? due;
        if (on.isAfter(due)) {
          status = EmiStatus.paidLate;
          bal = owed;
          final at = queue.indexWhere((q) => q.date.isAfter(on));
          queue.insert(at < 0 ? queue.length : at, _Item(on, null, amount));
        } else {
          status = EmiStatus.paid;
          bal = owed - amount;
        }
        outstanding = bal;
      } else if (past) {
        status = EmiStatus.overdue;
        amount = 0;
        bal = owed;
        outstanding = bal;
      } else {
        status = pendingSeen ? EmiStatus.upcoming : EmiStatus.pending;
        pendingSeen = true;
        bal = owed - scheduled;
      }

      rows.add(Instalment(
        number: i,
        due: due,
        opening: opening,
        interest: interest,
        emi: scheduled,
        amount: amount,
        closing: bal,
        rate: rate,
        status: status,
        revision: revision,
        credits: credits,
        paidOn: pay == null ? null : pay.paidOn ?? due,
      ));

      // A month in which the rate fell still carries some of the old interest,
      // so a full month at the new rate has to be out of reach too.
      if (pay == null &&
          !past &&
          bal > 0 &&
          scheduled <= interest &&
          scheduled <= (flat ? base : bal) * rate / 1200 &&
          queue.isEmpty) {
        neverEnds = true;
        break;
      }
      if (i == _max && bal > 0) neverEnds = true;
    }

    return LoanSchedule(
      rows: rows,
      outstanding: outstanding,
      currentRate: currentRate,
      neverEnds: neverEnds,
      latestRevision: revision,
      preEmiInterest: preEmi,
    );
  }
}
