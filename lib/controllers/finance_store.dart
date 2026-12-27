import 'dart:async';
import 'dart:math' as math;

import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../data/database.dart';
import '../data/repository.dart';
import '../domain/enums.dart';
import '../domain/loan_engine.dart';

class LoanView {
  LoanView(this.loan, this.events, this.terms, this.schedule);
  final Loan loan;
  final List<LoanEvent> events;
  final LoanTerms terms;
  final LoanSchedule schedule;

  double get repaid => loan.principal == 0
      ? 0
      : (1 - schedule.outstanding / loan.principal).clamp(0, 1).toDouble();
  List<int> get reminderDays => FinanceStore.parseDays(loan.reminderDays);
}

/// One line of money in or out. EMI lines are derived from the loan, never
/// stored a second time.
class LedgerItem {
  const LedgerItem({
    required this.date,
    required this.amount,
    required this.kind,
    required this.bucket,
    required this.icon,
    required this.note,
    this.entry,
    this.loanId,
  });
  final DateTime date;
  final int amount;
  final EntryKind kind;
  final String bucket;
  final String icon;
  final String note;
  final Entry? entry;
  final int? loanId;
  bool get isLoan => loanId != null;
}

class BucketSpend {
  const BucketSpend(this.name, this.icon, this.amount, this.budget);
  final String name;
  final String icon;
  final int amount;
  final int? budget;
}

class MonthSummary {
  const MonthSummary({
    required this.month,
    required this.income,
    required this.spend,
    required this.emi,
    required this.buckets,
    required this.items,
  });
  final DateTime month;
  final int income;
  final int spend;
  final int emi;
  final List<BucketSpend> buckets;
  final List<LedgerItem> items;
  int get out => spend + emi;
  int get saved => income - out;
  double? get savingRate => income == 0 ? null : saved / income;
}

enum InsightTone { good, warn, bad, info }

class Insight {
  const Insight(this.tone, this.title, this.body);
  final InsightTone tone;
  final String title;
  final String body;
}

/// The brain. Reads the database, derives every figure once, and every
/// screen, reminder and AI answer takes its numbers from here.
class FinanceStore extends GetxController {
  FinanceStore(this.repo, {DateTime Function()? clock}) : _clock = clock ?? today;

  final Repository repo;
  final DateTime Function() _clock;

  final categories = <Category>[].obs;
  final entries = <Entry>[].obs;
  final recurrings = <Recurring>[].obs;
  final assets = <Asset>[].obs;
  final settings = <String, String>{}.obs;
  final loans = <LoanView>[].obs;
  final ready = false.obs;

  /// Bumps after any derived figure changes.
  final version = 0.obs;

  List<Loan> _loans = [];
  List<LoanEvent> _events = [];
  List<LoanPayment> _payments = [];
  final _subs = <StreamSubscription>[];
  final _seen = <String>{};
  Timer? _debounce;

  DateTime get now => _clock();

  @override
  void onInit() {
    super.onInit();
    void on<T>(String key, Stream<T> s, void Function(T) set) => _subs.add(s.listen((v) {
          set(v);
          _seen.add(key);
          _debounce?.cancel();
          _debounce = Timer(Duration.zero, recompute);
        }));
    on('loans', repo.loans(), (v) => _loans = v);
    on('events', repo.events(), (v) => _events = v);
    on('payments', repo.payments(), (v) => _payments = v);
    on('categories', repo.categories(), categories.assignAll);
    on('entries', repo.entries(), entries.assignAll);
    on('recurrings', repo.recurrings(), recurrings.assignAll);
    on('assets', repo.assets(), assets.assignAll);
    on('settings', repo.settings(), (v) => settings.assignAll(v));
  }

  @override
  void onClose() {
    _debounce?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.onClose();
  }

  void recompute() {
    loans.assignAll([for (final l in _loans) _view(l)]);
    if (_seen.length == 8) ready.value = true;
    version.value++;
  }

  static List<int> parseDays(String s) =>
      s.split(',').map(int.tryParse).whereType<int>().toList();

  static LoanEventInput eventInput(LoanEvent e) => LoanEventInput(
        type: e.type,
        date: e.date,
        amount: e.amount,
        rate: e.rate,
        effect: e.effect,
        newEmi: e.newEmi,
      );

  LoanView _view(Loan l) {
    final events = _events.where((e) => e.loanId == l.id).toList();
    final terms = LoanTerms(
      principal: l.principal,
      rate: l.rate,
      start: l.startDate,
      firstEmi: l.firstEmi,
      tenure: l.tenure,
      emiOverride: l.emiOverride,
      method: l.method,
      rest: l.rest,
      events: events.map(eventInput).toList(),
      payments: {
        for (final p in _payments)
          if (p.loanId == l.id) p.number: PaymentInput(paidOn: p.paidOn, amount: p.amount),
      },
    );
    return LoanView(l, events, terms, LoanEngine.build(terms, now));
  }

  LoanView? loan(int id) => loans.firstWhereOrNull((l) => l.loan.id == id);
  Category? category(int id) => categories.firstWhereOrNull((c) => c.id == id);
  List<Category> categoriesOf(EntryKind k) => categories.where((c) => c.kind == k).toList();

  List<LoanView> get activeLoans => loans.where((l) => !l.schedule.closed).toList();
  int get totalOwed => loans.fold(0, (s, l) => s + l.schedule.outstanding);
  int get totalAssets => assets.fold(0, (s, a) => s + a.value);
  int get netWorth => totalAssets - totalOwed;

  /// Next unpaid and overdue EMIs of all loans, soonest first.
  List<(LoanView, Instalment)> get dues => [
        for (final l in loans) ...[
          for (final r in l.schedule.overdue) (l, r),
          if (l.schedule.next != null) (l, l.schedule.next!),
        ]
      ]..sort((a, b) => a.$2.due.compareTo(b.$2.due));

  List<Recurring> get toConfirm =>
      recurrings.where((r) => !r.nextDate.isAfter(now)).toList();

  List<LedgerItem> ledger(DateTime month) {
    final items = <LedgerItem>[
      for (final e in entries)
        if (e.date.sameMonth(month))
          LedgerItem(
            date: e.date,
            amount: e.amount,
            kind: e.kind,
            bucket: category(e.categoryId)?.name ?? '',
            icon: category(e.categoryId)?.icon ?? '',
            note: e.note,
            entry: e,
          ),
      for (final l in loans) ...[
        for (final r in l.schedule.rows)
          if (r.isPaid && r.paidOn!.sameMonth(month))
            LedgerItem(
              date: r.paidOn!,
              amount: r.amount,
              kind: EntryKind.expense,
              bucket: AppStrings.emiBucket,
              icon: 'loan',
              note: AppStrings.emiOf(l.loan.name, r.number),
              loanId: l.loan.id,
            ),
        for (final e in l.events)
          if (e.type == LoanEventType.prepayment && e.date.sameMonth(month))
            LedgerItem(
              date: e.date,
              amount: e.amount,
              kind: EntryKind.expense,
              bucket: AppStrings.emiBucket,
              icon: 'loan',
              note: AppStrings.prepaymentOf(l.loan.name),
              loanId: l.loan.id,
            ),
      ],
    ];
    return items..sort((a, b) => b.date.compareTo(a.date));
  }

  MonthSummary summary(DateTime month) {
    final items = ledger(month);
    var income = 0, spend = 0, emi = 0;
    final sums = <String, (String, int)>{};
    for (final i in items) {
      if (i.kind == EntryKind.income) {
        income += i.amount;
        continue;
      }
      i.isLoan ? emi += i.amount : spend += i.amount;
      sums[i.bucket] = (i.icon, (sums[i.bucket]?.$2 ?? 0) + i.amount);
    }
    int? budget(String name) => categories
        .firstWhereOrNull((c) => c.kind == EntryKind.expense && c.name == name)
        ?.budget;
    final buckets = [
      for (final e in sums.entries) BucketSpend(e.key, e.value.$1, e.value.$2, budget(e.key)),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
    return MonthSummary(
        month: month.monthStart,
        income: income,
        spend: spend,
        emi: emi,
        buckets: buckets,
        items: items);
  }

  int? get savingTarget => int.tryParse(settings['savingTarget'] ?? '');

  /// Rules, not AI: these work on every phone and never guess.
  List<Insight> get insights {
    final out = <Insight>[];
    final m = summary(now);
    for (final l in loans) {
      final s = l.schedule;
      if (s.overdue.isNotEmpty) {
        out.add(Insight(InsightTone.bad, AppStrings.insOverdue(l.loan.name),
            AppStrings.insOverdueBody(s.overdue.length)));
      }
      if (s.neverEnds) {
        out.add(Insight(InsightTone.bad, AppStrings.insNeverEnds(l.loan.name),
            AppStrings.insNeverEndsBody));
      }
    }
    for (final b in m.buckets) {
      final cap = b.budget;
      if (cap == null || cap == 0) continue;
      final ratio = b.amount / cap;
      if (ratio >= 1) {
        out.add(Insight(InsightTone.bad, AppStrings.insOver(b.name),
            AppStrings.insOverBody(Fmt.money(b.amount - cap), Fmt.money(cap))));
      } else if (ratio >= AppConstants.budgetWarnRatio) {
        out.add(Insight(InsightTone.warn, AppStrings.insNear(b.name),
            AppStrings.insNearBody(Fmt.money(cap - b.amount))));
      }
    }
    final past = [
      for (var i = 1; i <= AppConstants.comparisonMonths; i++) summary(addMonths(now.monthStart, -i))
    ].where((p) => p.spend > 0).toList();
    if (past.isNotEmpty) {
      for (final b in m.buckets.where((b) => b.icon != 'loan')) {
        final avg = past.fold<int>(
                0,
                (s, p) =>
                    s + (p.buckets.firstWhereOrNull((x) => x.name == b.name)?.amount ?? 0)) ~/
            past.length;
        if (avg > 0 &&
            b.amount > avg * AppConstants.spikeRatio &&
            b.amount - avg >= AppConstants.spikeMinimumPaise) {
          out.add(Insight(InsightTone.warn, AppStrings.insSpike(b.name),
              AppStrings.insSpikeBody(Fmt.money(b.amount), Fmt.money(avg), past.length)));
        }
      }
    }
    if (m.income > 0) {
      final emiRatio = m.emi / m.income;
      if (emiRatio >= AppConstants.heavyEmiRatio) {
        out.add(Insight(InsightTone.warn, AppStrings.insHeavyEmi(Fmt.percent(emiRatio)),
            AppStrings.insHeavyEmiBody));
      }
      final target = savingTarget;
      if (m.saved < 0) {
        out.add(Insight(
            InsightTone.bad, AppStrings.insNegative, AppStrings.insNegativeBody(Fmt.money(-m.saved))));
      } else if (target != null && target > 0) {
        out.add(m.saved >= target
            ? Insight(InsightTone.good, AppStrings.insOnTarget,
                AppStrings.insOnTargetBody(Fmt.money(m.saved), Fmt.money(target)))
            : Insight(InsightTone.warn, AppStrings.insShort(Fmt.money(target - m.saved)),
                AppStrings.insShortBody(Fmt.money(m.saved), Fmt.money(target))));
      }
    } else if (m.out > 0) {
      out.add(const Insight(
          InsightTone.info, AppStrings.insNoIncome, AppStrings.insNoIncomeBody));
    }
    return out;
  }

  /// Months that hold any record, newest first, always including this month.
  List<DateTime> get months {
    var first = now.monthStart;
    for (final e in entries) {
      if (e.date.isBefore(first)) first = e.date.monthStart;
    }
    for (final l in loans) {
      if (l.loan.firstEmi.isBefore(first)) first = l.loan.firstEmi.monthStart;
    }
    final n = math.min(monthsBetween(first, now), AppConstants.maxInstalments);
    return [for (var i = 0; i <= n; i++) addMonths(now.monthStart, -i)];
  }
}
