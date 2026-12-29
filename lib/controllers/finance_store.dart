import 'dart:async';
import 'dart:math' as math;

import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/lang.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import '../data/database.dart';
import '../data/repository.dart';
import '../domain/card_bill.dart';
import '../domain/enums.dart';
import '../domain/financial_year.dart';
import '../domain/home_loan_tax.dart';
import '../domain/income_split.dart';
import '../domain/loan_engine.dart';
import '../domain/milestones.dart';
import '../domain/prepay_rule.dart';

class LoanView {
  LoanView(this.loan, this.events, this.terms, this.schedule, this.prepays, this._now);
  final Loan loan;
  final List<LoanEvent> events;
  final LoanTerms terms;

  /// As things stand. Repeating prepayments change it only once confirmed.
  final LoanSchedule schedule;
  final List<RepeatPrepay> prepays;
  final DateTime _now;

  /// Repeating prepayments that still have payments to come.
  late final openPrepays = schedule.closed
      ? const <RepeatPrepay>[]
      : prepays.where((p) => !FinanceStore.prepayRule(p).finished).toList();

  /// Where the loan is heading if the repeating prepayments are kept up.
  late final forecast = openPrepays.isEmpty
      ? null
      : PrepayForecast.of(terms, openPrepays.map(FinanceStore.prepayRule).toList(), _now);

  /// Never more than is left to repay.
  int prepayAmount(RepeatPrepay p) =>
      math.min(FinanceStore.prepayRule(p).amountOn(p.nextDate), schedule.outstanding);

  /// Confirmed payments of one repeating prepayment.
  Iterable<LoanEvent> paidUnder(RepeatPrepay p) => events.where((e) => e.planId == p.id);

  double get repaid => loan.principal == 0
      ? 0
      : (1 - schedule.outstanding / loan.principal).clamp(0, 1).toDouble();
  List<int> get reminderDays => FinanceStore.parseDays(loan.reminderDays);
}

class CardView {
  const CardView(this.card, this.bill, this.purchases, this.payments);
  final CreditCard card;
  final CardBill bill;

  /// Counted purchases, newest first.
  final List<Entry> purchases;
  final List<CardPayment> payments;
  List<int> get reminderDays => FinanceStore.parseDays(card.reminderDays);
}

class IouView {
  const IouView(this.iou, this.payments);
  final Iou iou;
  final List<IouPayment> payments;
  int get left => iou.amount - payments.fold(0, (s, p) => s + p.amount);
  bool get settled => left <= 0;
}

class GoalView {
  const GoalView(this.goal, this.moves, this.target);
  final Goal goal;

  /// Newest first.
  final List<GoalMove> moves;
  final int target;
  int get saved => moves.fold(0, (s, m) => s + m.amount);
  int get left => math.max(0, target - saved);
  bool get reached => target > 0 && saved >= target;
  double get done => target == 0 ? 0 : (saved / target).clamp(0, 1).toDouble();

  /// Needed each month from [now] to be there in time.
  int? perMonth(DateTime now) {
    final by = goal.byDate;
    if (by == null || left == 0) return null;
    return (left / math.max(1, monthsBetween(now, by))).ceil();
  }

  /// Usual saving a month, from the last ones it was added to.
  int pace(DateTime now) {
    final from = addMonths(now, -AppConstants.comparisonMonths);
    final own = moves.where((m) => !m.opening);
    if (own.isEmpty) return 0;
    final recent = own.where((m) => m.date.isAfter(from)).fold(0, (s, m) => s + m.amount);
    final since = monthsBetween(own.last.date, now) + 1;
    return math.max(0, recent) ~/ math.min(since, AppConstants.comparisonMonths);
  }

  /// When it is reached if saving goes on as it has.
  DateTime? expected(DateTime now) {
    final p = pace(now);
    return left == 0 || p == 0 ? null : addMonths(now, (left / p).ceil());
  }
}

class PaperView {
  const PaperView(this.paper, this.pages);
  final Paper paper;
  final List<({int id, int paperId, bool pdf})> pages;
}

/// A home or vehicle with the loan on it and the rent it brings in.
class PropertyView {
  const PropertyView({
    required this.asset,
    required this.loans,
    required this.rentThisMonth,
    required this.rentLastYear,
  });
  final Asset asset;

  /// The linked loan and any top-ups on it.
  final List<LoanView> loans;
  final int rentThisMonth;

  /// Rent received in the last 12 months.
  final int rentLastYear;
  int get owed => loans.fold(0, (s, l) => s + l.schedule.outstanding);
  int get share => asset.value - owed;
  double get shareRatio => asset.value == 0 ? 0 : (share / asset.value).clamp(0, 1).toDouble();
  int get emi => loans.fold(0, (s, l) => s + (l.schedule.next?.emi ?? 0));
  double get rentYield => asset.value == 0 ? 0 : rentLastYear / asset.value;
}

class YearSummary {
  const YearSummary({
    required this.year,
    required this.income,
    required this.spend,
    required this.loans,
    required this.rent,
  });

  /// The financial year starting in April of this year.
  final int year;
  final int income, spend;
  final List<({LoanView loan, int interest, int principal})> loans;

  /// Rent received by property name.
  final Map<String, int> rent;
  int get interest => loans.fold(0, (s, l) => s + l.interest);
  int get principal => loans.fold(0, (s, l) => s + l.principal);
  HomeLoanTax homeLoanTax({required bool letOut}) {
    int sum(LoanCategory c, int Function(({LoanView loan, int interest, int principal})) of) =>
        loans.where((l) => l.loan.loan.category == c).fold(0, (s, l) => s + of(l));
    return HomeLoanTax(
        homeInterest: sum(LoanCategory.home, (l) => l.interest),
        topUpInterest: sum(LoanCategory.topUp, (l) => l.interest),
        principal: sum(LoanCategory.home, (l) => l.principal),
        letOut: letOut);
  }

  int get rentTotal => rent.values.fold(0, (s, v) => s + v);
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
  List<Category> _categories = const [];

  /// The language and currency in use.
  final words = ''.obs;
  final entries = <Entry>[].obs;
  final recurrings = <Recurring>[].obs;
  final assets = <Asset>[].obs;

  /// Income still to come, soonest first. Never part of any total.
  final expected = <ExpectedIncome>[].obs;
  final settings = <String, String>{}.obs;
  final cards = <CardView>[].obs;
  final ious = <IouView>[].obs;
  final loans = <LoanView>[].obs;
  final goals = <GoalView>[].obs;
  final papers = <PaperView>[].obs;
  final statements = <Statement>[].obs;
  final statementRows = <StatementRow>[].obs;
  final family = <FamilyFile>[].obs;
  final ready = false.obs;

  /// Bumps after any derived figure changes.
  final version = 0.obs;

  List<Loan> _loans = [];
  List<LoanEvent> _events = [];
  List<RepeatPrepay> _prepays = [];
  List<LoanPayment> _payments = [];
  List<CreditCard> _cards = [];
  List<CardPayment> _cardPayments = [];
  List<Iou> _ious = [];
  List<IouPayment> _iouPayments = [];
  List<Goal> _goals = [];
  List<GoalMove> _goalMoves = [];
  List<Paper> _papers = [];
  List<({int id, int paperId, bool pdf})> _paperPages = [];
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
    on('repeatPrepays', repo.repeatPrepays(), (v) => _prepays = v);
    on('payments', repo.payments(), (v) => _payments = v);
    on('categories', repo.categories(), (v) {
      _categories = v;
      _nameCategories();
    });
    on('entries', repo.entries(), entries.assignAll);
    on('recurrings', repo.recurrings(), recurrings.assignAll);
    on('assets', repo.assets(), assets.assignAll);
    on('expected', repo.expected(), expected.assignAll);
    on('cards', repo.cards(), (v) => _cards = v);
    on('cardPayments', repo.cardPayments(), (v) => _cardPayments = v);
    on('ious', repo.ious(), (v) => _ious = v);
    on('iouPayments', repo.iouPayments(), (v) => _iouPayments = v);
    on('goals', repo.goals(), (v) => _goals = v);
    on('goalMoves', repo.goalMoves(), (v) => _goalMoves = v);
    on('papers', repo.papers(), (v) => _papers = v);
    on('paperPages', repo.paperPages(), (v) => _paperPages = v);
    on('statements', repo.statements(), statements.assignAll);
    on('statementRows', repo.statementRows(), statementRows.assignAll);
    on('family', repo.family(), family.assignAll);
    on('settings', repo.settings().asyncMap(_words), (v) => settings.assignAll(v));
  }

  /// Sets the language and currency before anything is worded with them.
  Future<Map<String, String>> _words(Map<String, String> s) async {
    Fmt.currency = s['currency'] ?? Fmt.rupee;
    final wanted = Lang.resolve(s['language']);
    if (wanted != Lang.code || !Lang.ready) {
      await Lang.use(wanted);
      _nameCategories();
    }
    words.value = '${Lang.code} ${Fmt.currency}';
    return s;
  }

  /// The built-in categories are kept in English and shown in the user's language.
  void _nameCategories() => categories.assignAll(
      [for (final c in _categories) c.locked ? c.copyWith(name: Lang.tr(c.name)) : c]);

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
    cards.assignAll([for (final c in _cards) _cardView(c)]);
    ious.assignAll([
      for (final i in _ious) IouView(i, _iouPayments.where((p) => p.iouId == i.id).toList())
    ]);
    papers.assignAll([
      for (final p in _papers)
        PaperView(p, _paperPages.where((x) => x.paperId == p.id).toList())
    ]);
    goals.assignAll([
      for (final g in _goals)
        GoalView(g, _goalMoves.where((m) => m.goalId == g.id).toList(),
            g.months == null ? g.target : g.months! * usualMonth)
    ]);
    if (_seen.length == _subs.length) ready.value = true;
    version.value++;
  }

  static List<int> parseDays(String s) =>
      s.split(',').map(int.tryParse).whereType<int>().toList();

  static String joinDays(Iterable<int> days) =>
      (days.toList()..sort((a, b) => b - a)).join(',');

  static LoanEventInput eventInput(LoanEvent e) => LoanEventInput(
        type: e.type,
        date: e.date,
        amount: e.amount,
        rate: e.rate,
        effect: e.effect,
        newEmi: e.newEmi,
      );

  static PrepayRule prepayRule(RepeatPrepay p) => PrepayRule(
        amount: p.amount,
        start: p.startedOn,
        next: p.nextDate,
        day: p.day,
        every: p.everyMonths,
        ends: p.endsOn,
        stepUp: p.stepUp,
        effect: p.effect,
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
    return LoanView(l, events, terms, LoanEngine.build(terms, now),
        _prepays.where((p) => p.loanId == l.id).toList(), now);
  }

  CardView _cardView(CreditCard c) {
    final bought = entries
        .where((e) =>
            e.cardId == c.id && e.kind == EntryKind.expense && !e.date.isBefore(c.openedOn))
        .toList();
    final paid = _cardPayments.where((p) => p.cardId == c.id).toList();
    return CardView(
        c,
        cardBill(
          opening: c.opening,
          openedOn: c.openedOn,
          statementDay: c.statementDay,
          dueDay: c.dueDay,
          purchases: bought.map((e) => (e.date, e.amount)),
          payments: paid.map((p) => (p.date, p.amount)),
          now: now,
        ),
        bought,
        paid);
  }

  CardView? card(int? id) => cards.firstWhereOrNull((c) => c.card.id == id);
  IouView? iou(int id) => ious.firstWhereOrNull((i) => i.iou.id == id);
  Asset? asset(int? id) => assets.firstWhereOrNull((a) => a.id == id);
  LoanView? loan(int id) => loans.firstWhereOrNull((l) => l.loan.id == id);
  Category? category(int id) => categories.firstWhereOrNull((c) => c.id == id);
  List<Category> categoriesOf(EntryKind k) => categories.where((c) => c.kind == k).toList();

  List<LoanView> get activeLoans => loans.where((l) => !l.schedule.closed).toList();
  int get totalOwed => loans.fold(0, (s, l) => s + l.schedule.outstanding);
  int get totalAssets => assets.fold(0, (s, a) => s + a.value);
  int get cardsOwed => cards.fold(0, (s, c) => s + c.bill.owed);
  int _iouLeft(IouKind k) =>
      ious.where((i) => i.iou.kind == k && !i.settled).fold(0, (s, i) => s + i.left);
  int get lentOut => _iouLeft(IouKind.lent);
  int get borrowed => _iouLeft(IouKind.borrowed);

  /// Everything owned and owed, each counted once.
  int get totalOwned => totalAssets + lentOut;
  int get totalDebt => totalOwed + cardsOwed + borrowed;
  int get netWorth => totalOwned - totalDebt;

  /// Next unpaid and overdue EMIs of all loans, soonest first.
  List<(LoanView, Instalment)> get dues => [
        for (final l in loans) ...[
          for (final r in l.schedule.overdue) (l, r),
          if (l.schedule.next != null) (l, l.schedule.next!),
        ]
      ]..sort((a, b) => a.$2.due.compareTo(b.$2.due));

  List<Recurring> get toConfirm =>
      recurrings.where((r) => !r.nextDate.isAfter(now)).toList();

  /// Repeating bills due in the next few days, so one paid early is ticked
  /// off instead of typed in again.
  List<Recurring> get comingUp => recurrings
      .where((r) =>
          r.kind == EntryKind.expense &&
          r.nextDate.isAfter(now) &&
          daysBetween(now, r.nextDate) <= AppConstants.upcomingBillDays)
      .toList();

  List<CardView> get cardsDue => cards.where((c) => c.bill.toPay > 0).toList()
    ..sort((a, b) => a.bill.dueOn.compareTo(b.bill.dueOn));

  List<SplitRule> get splitRules => SplitRule.decode(settings[Repository.splitKey]);

  /// Percent of income no rule has claimed: the guilt-free share.
  double get unclaimedShare => AppConstants.fullShare - SplitRule.total(splitRules);

  /// EMIs not yet paid that fall due by the end of this month.
  int get emisDue =>
      dues.where((d) => !d.$2.due.isAfter(now.monthEnd)).fold(0, (s, d) => s + d.$2.emi);

  List<(LoanView, RepeatPrepay)> _prepaysWhere(bool Function(RepeatPrepay) test) => [
        for (final l in loans)
          for (final p in l.openPrepays)
            if (test(p)) (l, p)
      ]..sort((a, b) => a.$2.nextDate.compareTo(b.$2.nextDate));

  /// Repeating prepayments whose date has come, to confirm or skip.
  List<(LoanView, RepeatPrepay)> get prepaysDue =>
      _prepaysWhere((p) => !p.nextDate.isAfter(now));
  List<(LoanView, RepeatPrepay)> get prepaysSoon => _prepaysWhere((p) => prepaySoon(p));
  bool prepaySoon(RepeatPrepay p) =>
      p.nextDate.isAfter(now) && daysBetween(now, p.nextDate) <= AppConstants.upcomingBillDays;

  /// Repeating prepayments still to confirm that fall due by the end of this
  /// month. Set aside like an EMI, so the money is not called safe to spend.
  int get prepaysThisMonth => loans.fold(0, (s, l) {
        final planned = l.openPrepays
            .expand((p) => prepayRule(p).payments(until: now.monthEnd))
            .fold(0, (t, x) => t + x.$2);
        return s + math.min(planned, math.max(0, l.schedule.outstanding));
      });

  static DateTime nextAfter(Recurring r, DateTime d) =>
      addMonths(d, r.everyMonths, anchorDay: r.day);

  /// What a repeating entry is expected to be. One that varies is the average
  /// of its latest real amounts, or the typed amount until there is one.
  int estimate(Recurring r) {
    if (!r.varies) return r.amount;
    final real = entries.where((e) => e.recurringId == r.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final last = real.take(AppConstants.billAverageOf);
    return last.isEmpty ? r.amount : last.fold(0, (s, e) => s + e.amount) ~/ last.length;
  }

  /// The latest payment of a repeating entry, from its entries or, before
  /// there are any, from what was typed.
  DateTime? lastPaid(Recurring r) {
    var last = r.lastPaid;
    for (final e in entries.where((e) => e.recurringId == r.id)) {
      if (last == null || e.date.isAfter(last)) last = e.date;
    }
    return last;
  }

  /// Expected by the end of this month, late ones included.
  List<ExpectedIncome> get expectedThisMonth =>
      expected.where((e) => !e.date.isAfter(now.monthEnd)).toList();

  /// Guilt-free money if everything expected this month does come.
  IncomeSplit? get guiltFreeIfReceived {
    final more = expectedThisMonth.fold(0, (s, e) => s + e.amount);
    return more == 0 || splitRules.isEmpty ? null : _split(more);
  }

  String expectedName(ExpectedIncome e) =>
      e.note.isEmpty ? category(e.categoryId)?.name ?? '' : e.note;

  String billName(Recurring r) =>
      r.note.isEmpty ? category(r.categoryId)?.name ?? '' : r.note;

  /// Repeating bills spread evenly, so a yearly one counts a twelfth.
  int billsPerMonth([bool Function(Recurring)? test]) => recurrings
      .where((r) => r.kind == EntryKind.expense && (test == null || test(r)))
      .fold(0, (s, r) => s + estimate(r) ~/ r.everyMonths);

  /// The whole percent of income [r] tends to need, when that is clearly more
  /// than it has. Bills use their estimate, other spending the last months.
  double? shareNeeded(SplitRule r) {
    if (r.categories.isEmpty || r.emis) return null;
    final past = [
      for (var i = 1; i <= AppConstants.comparisonMonths; i++) summary(addMonths(now.monthStart, -i))
    ].where((m) => m.income > 0).toList();
    final income = past.isEmpty
        ? summary(now).income
        : past.fold(0, (s, m) => s + m.income) ~/ past.length;
    if (income == 0) return null;
    final need = _usualSpend(r.categories, past);
    final percent = (need * 100 / income).ceilToDouble();
    return percent > r.percent + AppConstants.shareSlack ? percent : null;
  }

  /// Bills by their estimate, and other spending averaged over [past].
  int _usualSpend(Set<int> categories, List<MonthSummary> past) {
    var other = 0;
    for (final m in past) {
      for (final i in m.items) {
        final e = i.entry;
        if (e != null &&
            e.kind == EntryKind.expense &&
            e.recurringId == null &&
            categories.contains(e.categoryId)) {
          other += e.amount;
        }
      }
    }
    return billsPerMonth((b) => categories.contains(b.categoryId)) +
        (past.isEmpty ? 0 : other ~/ past.length);
  }

  /// What usually goes out each month in [categories]: the last months, or
  /// this one while there is nothing older.
  int usualSpend(Set<int> categories) {
    final past = [
      for (var i = 1; i <= AppConstants.comparisonMonths; i++) summary(addMonths(now.monthStart, -i))
    ].where((m) => m.items.isNotEmpty).toList();
    return _usualSpend(categories, past.isEmpty ? [summary(now)] : past);
  }

  /// What a normal month costs: usual spending, bills and EMIs.
  int get usualMonth =>
      usualSpend({for (final c in categoriesOf(EntryKind.expense)) c.id}) + monthlyEmis;

  int get goalsSaved => goals.fold(0, (s, g) => s + g.saved);
  GoalView? goal(int id) => goals.firstWhereOrNull((g) => g.goal.id == id);
  PaperView? paper(int id) => papers.firstWhereOrNull((p) => p.paper.id == id);

  /// Put into goals this month, less what was taken out.
  int get savedToGoals => goals.fold(
      0,
      (s, g) =>
          s +
          g.moves
              .where((m) => !m.opening && m.date.sameMonth(now))
              .fold(0, (t, m) => t + m.amount));

  /// Bills that come so rarely that money has to be put aside for them.
  List<Recurring> get yearlyCosts => recurrings
      .where((r) => r.kind == EntryKind.expense && r.everyMonths >= AppConstants.yearlyFrom)
      .toList();
  int get yearlyPerMonth => billsPerMonth((r) => r.everyMonths >= AppConstants.yearlyFrom);

  /// What should be put aside for [r] by now, so the rest fits in the months
  /// still to come.
  int readyFor(Recurring r) {
    final left = monthsBetween(now, r.nextDate).clamp(0, r.everyMonths);
    return estimate(r) * (r.everyMonths - left) ~/ r.everyMonths;
  }

  DebtFree get debtFree => DebtFree.of([
        for (final l in loans)
          (
            name: l.loan.name,
            principal: l.loan.principal,
            schedule: l.forecast?.after ?? l.schedule,
            ends: l.forecast == null ? l.schedule.payoff : l.forecast!.ends,
          )
      ], now);

  int get monthlyEmis => activeLoans.fold(0, (s, l) => s + (l.schedule.next?.emi ?? 0));
  int get monthlyPrepays => loans.fold(
      0, (s, l) => s + l.openPrepays.fold(0, (t, p) => t + l.prepayAmount(p) ~/ p.everyMonths));

  /// Repeating bills still to confirm this month, by category.
  Map<int, int> get billsDue {
    final due = <int, int>{};
    for (final r in recurrings.where((r) => r.kind == EntryKind.expense)) {
      for (var d = r.nextDate; !d.isAfter(now.monthEnd); d = nextAfter(r, d)) {
        due[r.categoryId] = (due[r.categoryId] ?? 0) + estimate(r);
      }
    }
    return due;
  }

  /// This month against the user's own rules.
  IncomeSplit get incomeSplit => _split(0);

  IncomeSplit _split(int moreIncome) {
    final m = summary(now);
    final spent = <int, int>{};
    for (final i in m.items) {
      if (i.entry != null && i.kind == EntryKind.expense) {
        final c = i.entry!.categoryId;
        spent[c] = (spent[c] ?? 0) + i.amount;
      }
    }
    return IncomeSplit.of(
      rules: splitRules,
      income: m.income + moreIncome,
      spent: spent,
      due: billsDue,
      emiSpent: m.emi,
      emiDue: emisDue + prepaysThisMonth,
      days: daysBetween(now, now.monthEnd) + 1,
      toGoals: savedToGoals,
    );
  }

  /// Null until there are rules and this month has income: without both, any
  /// figure called safe would be a guess.
  IncomeSplit? get guiltFree {
    final s = incomeSplit;
    return s.uses.isEmpty || s.income == 0 ? null : s;
  }

  /// A record that looks like the one about to be saved. An EMI of the same
  /// amount counts too, because the loan already adds it.
  LedgerItem? findDuplicate({
    required EntryKind kind,
    required int amount,
    required int categoryId,
    required DateTime date,
    int withinDays = 0,
    int? exceptId,
  }) {
    bool near(DateTime d, int days) => daysBetween(date, d).abs() <= days;
    final e = entries.firstWhereOrNull((e) =>
        e.id != exceptId &&
        e.kind == kind &&
        e.amount == amount &&
        e.categoryId == categoryId &&
        near(e.date, withinDays));
    if (e != null) return _entryItem(e);
    if (kind == EntryKind.income) return null;
    for (final l in loans) {
      for (final r in l.schedule.rows) {
        if (r.emi == amount && near(r.paidOn ?? r.due, AppConstants.duplicateWindowDays)) {
          return _emiItem(l, r);
        }
      }
    }
    return null;
  }

  List<Asset> get properties => assets.where((a) => a.type == AssetType.property).toList();
  bool isRent(Category? c) => c != null && c.locked && c.icon == 'rent';
  bool isOneTime(Category? c) => c != null && c.locked && c.icon == 'oneTime';
  bool isBills(Category? c) => c != null && c.locked && c.icon == 'bills';
  bool isCardCategory(Category? c) => c != null && c.locked && c.icon == 'card';
  Category? get rentCategory => categories.firstWhereOrNull(isRent);

  PropertyView property(Asset a) {
    final rent = entries.where((e) => e.assetId == a.id && e.kind == EntryKind.income);
    final yearAgo = addMonths(now, -12);
    return PropertyView(
      asset: a,
      loans: [
        for (final l in loans)
          if (a.loanId != null && (l.loan.id == a.loanId || l.loan.parentId == a.loanId)) l
      ],
      rentThisMonth:
          rent.where((e) => e.date.sameMonth(now)).fold(0, (s, e) => s + e.amount),
      rentLastYear: rent
          .where((e) => e.date.isAfter(yearAgo) && !e.date.isAfter(now))
          .fold(0, (s, e) => s + e.amount),
    );
  }

  /// Rent entries that name no property.
  int get unlinkedRent => entries.where((e) => e.assetId == null && isRent(category(e.categoryId))).length;

  YearSummary financialYear(int year) {
    var income = 0, spend = 0;
    final rent = <String, int>{};
    for (final e in entries) {
      if (financialYearOf(e.date) != year) continue;
      if (e.kind == EntryKind.expense) {
        spend += e.amount;
        continue;
      }
      income += e.amount;
      if (isRent(category(e.categoryId))) {
        final name = asset(e.assetId)?.name ?? AppStrings.noProperty;
        rent[name] = (rent[name] ?? 0) + e.amount;
      }
    }
    final paid = [
      for (final l in loans)
        () {
          final y = loanYear(l.terms, l.schedule, year);
          return (loan: l, interest: y.interest, principal: y.principal);
        }()
    ].where((l) => l.interest + l.principal > 0).toList();
    return YearSummary(year: year, income: income, spend: spend, loans: paid, rent: rent);
  }

  /// Financial years with any record, newest first.
  List<int> get financialYears => {for (final m in months) financialYearOf(m)}.toList();

  LedgerItem _entryItem(Entry e) => LedgerItem(
        date: e.date,
        amount: e.amount,
        kind: e.kind,
        bucket: category(e.categoryId)?.name ?? '',
        icon: category(e.categoryId)?.icon ?? '',
        note: e.note,
        entry: e,
      );

  LedgerItem _emiItem(LoanView l, Instalment r) => LedgerItem(
        date: r.paidOn ?? r.due,
        amount: r.isPaid ? r.amount : r.emi,
        kind: EntryKind.expense,
        bucket: AppStrings.emiBucket,
        icon: 'loan',
        note: AppStrings.emiOf(l.loan.name, r.number),
        loanId: l.loan.id,
      );

  List<LedgerItem> ledger(DateTime month) {
    final items = <LedgerItem>[
      for (final e in entries)
        if (e.date.sameMonth(month)) _entryItem(e),
      for (final l in loans) ...[
        for (final r in l.schedule.rows)
          if (r.isPaid && r.paidOn!.sameMonth(month)) _emiItem(l, r),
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
    for (final c in cardsDue) {
      if (c.bill.dueOn.isBefore(now)) {
        out.add(Insight(InsightTone.bad, AppStrings.insCardLate(c.card.name),
            AppStrings.insCardLateBody(Fmt.money(c.bill.toPay), Fmt.dayShort(c.bill.dueOn))));
      }
    }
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
    for (final u in guiltFree?.uses ?? const <RuleUse>[]) {
      if (u.over > 0 && !u.rule.keptAside) {
        out.add(Insight(InsightTone.bad, AppStrings.insRuleOver(u.rule.name),
            AppStrings.insRuleOverBody(Fmt.money(u.over), Fmt.rate(u.rule.percent),
                u.coveredBy?.name, u.shortfall > 0)));
      }
    }
    if (m.income > 0) {
      final emiRatio = m.emi / m.income;
      if (!splitRules.any((r) => r.emis) && emiRatio >= AppConstants.heavyEmiRatio) {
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
      out.add(Insight(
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
