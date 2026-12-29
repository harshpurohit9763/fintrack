// Makes a backup file full of made-up data for showing the app to someone.
// It covers two years up to today, so make a new one shortly before a demo.
//
//   dart run tool/make_demo.dart [where to save it]
//
// In the app: Settings, Restore a backup. The password is [password] below.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:pdf/widgets.dart' as pw;

import '../lib/core/utils/dates.dart';
import '../lib/data/database.dart';
import '../lib/data/repository.dart';
import '../lib/domain/enums.dart';
import '../lib/domain/income_split.dart';
import '../lib/services/backup_service.dart';

const password = 'demo1234';
const months = 24;

final now = today();
final start = addMonths(now.monthStart, -months);

/// The [d]th of the [m]th month of the story.
DateTime on(int m, int d) => addMonths(start, m, anchorDay: d);
bool past(DateTime d) => !d.isAfter(now);
String iso(DateTime d) => d.toIso8601String().substring(0, 10);

Future<void> main(List<String> args) async {
  final out = File(args.isEmpty ? 'fintrack-demo.ftb' : args.first);
  final db = AppDatabase(NativeDatabase.memory());
  final demo = Demo(db);
  await demo.fill();
  out.writeAsBytesSync(await BackupService(demo.repo).export(password));
  final n = await db.select(db.entries).get();
  stdout.writeln('${out.path}: ${n.length} entries, ${iso(start)} to ${iso(now)}');
  await db.close();
}

class Demo {
  Demo(this.db);
  final AppDatabase db;
  late final repo = Repository(db);
  final r = Random(2026);
  late final Map<String, int> cat;
  late final int studio, rewards, travel;

  int between(int low, int high, [int step = 1]) =>
      (low + r.nextInt((high - low) ~/ step + 1) * step) * 100;
  T pick<T>(List<T> l) => l[r.nextInt(l.length)];

  Future<void> fill() async {
    await repo.addCategory('Gifts', 'other');
    await repo.addCategory('House help', 'home');
    cat = {for (final c in await db.select(db.categories).get()) c.name: c.id};
    const budgets = {
      'Food': 9000, 'Groceries': 15000, 'Transport': 9000, 'Shopping': 12000, 'Entertainment': 4000,
    };
    for (final b in budgets.entries) {
      await repo.setBudget(cat[b.key]!, b.value * 100);
    }
    final (home, car) = await loans();
    await assets(home, car);
    rewards = await card('Rewards card', 18, 5);
    travel = await card('Travel card', 8, 26);
    await repeating();
    await daily();
    await trips();
    await oneTime();
    await payCard(rewards, 18, 5);
    await payCard(travel, 8, 26);
    await people();
    await goals();
    await papers(home);
    await family();
    await repo.saveSplitRules([
      const SplitRule(id: 1, name: 'EMIs', percent: 35, emis: true),
      SplitRule(id: 2, name: 'Bills and home', percent: 15, categories: ids(['Bills', 'House help', 'Education'])),
      SplitRule(id: 3, name: 'Daily needs', percent: 20, categories: ids(['Food', 'Groceries', 'Transport', 'Health'])),
      const SplitRule(id: 4, name: 'Savings', percent: 14),
    ]);
    await repo.setSetting('welcomed', '1');
    await repo.setSetting('since', iso(start));
  }

  Set<int> ids(List<String> names) => {for (final n in names) cat[n]!};

  Future<int> loan(String name, String lender, LoanCategory c, int principal, double rate, DateTime from,
      int tenure, {int day = 5, Set<int> late = const {}}) async {
    final first = addMonths(from.monthStart, 1, anchorDay: day);
    var paid = 0;
    while (paid < tenure && past(addMonths(first, paid, anchorDay: day))) {
      paid++;
    }
    final id = await repo.saveLoan(
        LoansCompanion.insert(
            name: name,
            lender: lender,
            category: c,
            method: InterestMethod.reducing,
            rest: InterestRest.monthly,
            principal: principal * 100,
            rate: rate,
            startDate: from,
            firstEmi: first,
            tenure: tenure,
            reminderDays: '7,3,1,0'),
        paidThrough: paid);
    for (final n in late.where((n) => n <= paid)) {
      await repo.setPayment(id, n, paidOn: addMonths(first, n - 1, anchorDay: day).add(const Duration(days: 3)));
    }
    return id;
  }

  Future<(int, int)> loans() async {
    final home = await loan('Home loan', 'Sunrise Bank', LoanCategory.home, 4200000, 8.75, on(0, 5), 240, late: {9});
    final car = await loan('Car loan', 'Metro Finance', LoanCategory.car, 650000, 9.2, on(3, 12), 60, day: 10);
    await loan('Personal loan', 'Sunrise Bank', LoanCategory.personal, 120000, 13, on(0, 10), 12, day: 15);
    for (final (m, rate) in [(4, 8.5), (8, 8.25), (13, 8.0)]) {
      await repo.addEvent(LoanEventsCompanion.insert(
          loanId: home,
          type: LoanEventType.rateChange,
          date: on(m, 15),
          rate: Value(rate),
          effect: EmiEffect.changeTenure));
    }
    await repo.addEvent(LoanEventsCompanion.insert(
        loanId: home,
        type: LoanEventType.prepayment,
        date: on(11, 14),
        amount: const Value(15000000),
        effect: EmiEffect.changeTenure));
    final dates = [for (var m = 15; past(on(m, 10)); m += 3) on(m, 10)];
    final plan = await db.into(db.repeatPrepays).insert(RepeatPrepaysCompanion.insert(
        loanId: home,
        amount: 1000000,
        startedOn: on(15, 10),
        nextDate: addMonths(dates.last, 3, anchorDay: 10),
        day: 10,
        everyMonths: 3,
        effect: EmiEffect.changeTenure,
        reminderDays: '3,1,0'));
    for (final d in dates) {
      await repo.addEvent(LoanEventsCompanion.insert(
          loanId: home,
          type: LoanEventType.prepayment,
          date: d,
          amount: const Value(1000000),
          effect: EmiEffect.changeTenure,
          planId: Value(plan)));
    }
    return (home, car);
  }

  Future<int> asset(String name, AssetType type, int value, double growth, String note, [int? loan]) =>
      db.into(db.assets).insert(AssetsCompanion.insert(
          name: name,
          type: type,
          value: value * 100,
          valuedOn: now,
          growth: growth,
          note: note,
          loanId: Value(loan)));

  Future<void> assets(int home, int car) async {
    await asset('Our flat', AssetType.property, 6800000, 5, '2 BHK, where we live', home);
    studio = await asset('Studio flat', AssetType.property, 2400000, 4, 'Let out');
    await asset('Family car', AssetType.vehicle, 610000, -12, '', car);
    await asset('Gold', AssetType.gold, 380000, 7, 'Jewellery and coins');
    await asset('Fixed deposit', AssetType.fixedDeposit, 250000, 7, 'Matures next year');
    await asset('Index fund', AssetType.mutualFund, 540000, 10, '');
  }

  Future<int> card(String name, int statement, int due) => db.into(db.cards).insert(CardsCompanion.insert(
      name: name, opening: 0, openedOn: start, statementDay: statement, dueDay: due, reminderDays: '3,1,0'));

  /// Every closed statement is paid in full a day before it is due.
  Future<void> payCard(int id, int statement, int due) async {
    final bought = await (db.select(db.entries)..where((e) => e.cardId.equals(id))).get();
    var paid = 0;
    for (var m = 0; m <= months; m++) {
      final closed = on(m, statement);
      final day = (due > statement ? on(m, due) : on(m + 1, due)).subtract(const Duration(days: 1));
      if (!past(day)) break;
      final owed = bought.where((e) => !e.date.isAfter(closed)).fold(0, (s, e) => s + e.amount) - paid;
      if (owed <= 0) continue;
      await repo.addCardPayment(id, owed, day);
      paid += owed;
    }
  }

  Future<void> spend(String c, int amount, DateTime d, String note,
      {PaymentMode mode = PaymentMode.upi, int? card, int? bill, int? asset, EntryKind kind = EntryKind.expense}) async {
    if (!past(d)) return;
    await repo.addEntry(EntriesCompanion.insert(
        kind: kind,
        amount: amount,
        categoryId: cat[c]!,
        date: d,
        note: note,
        mode: Value(card == null ? mode : PaymentMode.creditCard),
        cardId: Value(card),
        assetId: Value(asset),
        recurringId: Value(bill)));
  }

  /// A repeating entry and everything paid under it. [amount] is in rupees and
  /// may differ by date. [open] leaves the latest one for the user to confirm.
  Future<void> repeat(String c, String note, int day, int Function(DateTime d) amount,
      {int every = 1,
      int from = 0,
      bool varies = false,
      bool open = false,
      EntryKind kind = EntryKind.expense,
      PaymentMode mode = PaymentMode.upi,
      int? card,
      int? asset}) async {
    final dates = [for (var m = from; past(on(m, day)); m += every) on(m, day)];
    if (open) dates.removeLast();
    final next = addMonths(dates.last, every, anchorDay: day);
    final id = await repo.addRecurring(RecurringsCompanion.insert(
        kind: kind,
        amount: amount(next) * 100,
        categoryId: cat[c]!,
        note: note,
        mode: Value(card == null ? mode : PaymentMode.creditCard),
        day: day,
        nextDate: next,
        cardId: Value(card),
        assetId: Value(asset),
        reminderDays: Value(kind == EntryKind.expense ? '3,1,0' : ''),
        everyMonths: Value(every),
        varies: Value(varies)));
    for (final d in dates) {
      await spend(c, amount(d) * 100, d, note, kind: kind, mode: mode, card: card, bill: id, asset: asset);
    }
  }

  Future<void> repeating() async {
    int from(DateTime d) => monthsBetween(start, d);
    const income = EntryKind.income, net = PaymentMode.netBanking;
    await repeat('Salary', 'Salary', 1, (d) => from(d) < 4 ? 132000 : from(d) < 16 ? 145000 : 162000,
        kind: income, mode: net);
    await repeat('Rent received', 'Studio flat rent', 4, (d) => from(d) < 11 ? 15000 : 16500,
        kind: income, asset: studio);
    // Dearer when the fans and the cooler run.
    const power = [1450, 1500, 2100, 3100, 3900, 3600, 2700, 2500, 2400, 2200, 1600, 1450];
    await repeat('Bills', 'Electricity', 12, (d) => power[d.month - 1] + r.nextInt(300), varies: true);
    await repeat('Bills', 'Water', min(28, now.subtract(const Duration(days: 1)).day), (d) => 380 + r.nextInt(120),
        varies: true, open: true);
    await repeat('Bills', 'Cooking gas', 9, (d) => 860 + r.nextInt(60), every: 2, varies: true);
    await repeat('Bills', 'Broadband', 7, (_) => 2399, every: 3, from: 1);
    await repeat('Bills', 'Mobile recharge', 16, (_) => 698);
    await repeat('Bills', 'Society maintenance', 6, (d) => from(d) < 13 ? 3200 : 3500);
    await repeat('Entertainment', 'Video streaming', 20, (_) => 649, card: rewards);
    await repeat('House help', 'Cook and cleaning', 3, (d) => from(d) < 12 ? 4500 : 5000, mode: PaymentMode.cash);
    await repeat('Education', 'School fees', 8, (d) => from(d) < 16 ? 16500 : 18000, every: 3, from: 1, mode: net);
    await repeat('Bills', 'Car insurance', 11, (_) => 14800, every: 12, from: 3, card: rewards);
    await repeat('Bills', 'Term insurance', 18, (_) => 21500, every: 12, from: 6, mode: net);
    await repeat('Health', 'Family health insurance', 21, (_) => 26400, every: 12, from: 9, card: rewards);
    await repeat('Bills', 'Property tax', 24, (_) => 9200, every: 12, from: 5, mode: net);
  }

  Future<void> daily() async {
    for (var d = start; past(d); d = d.add(const Duration(days: 1))) {
      final weekend = d.weekday >= DateTime.saturday, festive = d.month == 10 || d.month == 11;
      if (d.weekday == DateTime.sunday) {
        await spend('Groceries', between(1500, 2600, 5), d, 'Weekly groceries', card: rewards);
      }
      if (r.nextDouble() < .32) {
        await spend('Groceries', between(120, 620, 10), d, pick(['Vegetables', 'Milk and bread', 'Fruit', 'Corner shop']));
      }
      if (weekend && r.nextDouble() < .55) {
        await spend('Food', between(650, 1900, 10), d, pick(['Family dinner', 'Lunch out', 'Pizza night']), card: rewards);
      }
      if (!weekend && r.nextDouble() < .35) {
        await spend('Food', between(60, 320, 10), d, pick(['Lunch at work', 'Tea and snacks', 'Coffee', 'Breakfast']),
            mode: r.nextBool() ? PaymentMode.upi : PaymentMode.cash);
      }
      if (!weekend && r.nextDouble() < .22) {
        await spend('Transport', between(90, 380, 10), d, pick(['Cab to office', 'Metro card', 'Auto']));
      }
      if (d.day == 6 || d.day == 21) {
        await spend('Transport', between(1800, 2600, 50), d, 'Petrol', card: rewards);
      }
      if (r.nextDouble() < (festive ? .2 : .1)) {
        final (note, low, high) = pick([
          ('Clothes', 1200, 4200), ('Home things', 500, 2600), ('Shoes', 1400, 3800), ('Books and toys', 350, 1400),
        ]);
        await spend('Shopping', between(low, high, 50), d, note, card: r.nextDouble() < .7 ? rewards : null);
      }
      if (r.nextDouble() < .06) {
        await spend('Health', between(250, 1600, 10), d, pick(['Medicines', 'Doctor visit', 'Dentist', 'Blood test']));
      }
      if (weekend && r.nextDouble() < .16) {
        await spend('Entertainment', between(500, 1500, 10), d, pick(['Movie tickets', 'Bowling', 'Museum', 'Concert']));
      }
      if (r.nextDouble() < .03) {
        await spend('Gifts', between(500, 2500, 100), d, pick(['Birthday gift', 'Wedding gift', 'Donation']));
      }
    }
  }

  Future<void> trips() async {
    for (final (m, place, fare, stay) in [
      (5, 'Goa', 21400, 18600), (13, 'Jaipur', 7800, 11200), (17, 'Kerala', 24800, 27500), (22, 'Manali', 13600, 14900),
    ]) {
      await spend('Travel', fare * 100, on(m, 2), '$place tickets', card: travel);
      await spend('Travel', stay * 100, on(m, 17), '$place hotel', card: travel);
      for (var d = 17; d < 21; d++) {
        await spend('Travel', between(900, 2600, 50), on(m, d), pick(['$place food', '$place sightseeing', '$place cab']));
      }
    }
  }

  Future<void> oneTime() async {
    Future<void> got(int m, int day, int rupees, String note) => spend('One-time income', rupees * 100, on(m, day), note,
        kind: EntryKind.income, mode: PaymentMode.netBanking);
    await got(8, 19, 12400, 'Income tax refund');
    await got(11, 10, 180000, 'Yearly bonus');
    await got(14, 22, 28000, 'Freelance website');
    await got(20, 17, 9800, 'Income tax refund');
    await got(23, 10, 210000, 'Yearly bonus');
    await spend('Shopping', 5499000, on(11, 18), 'Washing machine and TV', card: rewards);
    await spend('Shopping', 3299000, on(23, 14), 'Phone', card: rewards);
    await spend('Other', 640000, on(19, 13), 'Bathroom repair', mode: PaymentMode.cash);
    final salary = cat['One-time income']!;
    for (final (days, rupees, note) in [(16, 35000, 'Freelance app design'), (75, 42000, 'Fixed deposit interest')]) {
      await repo.saveExpected(ExpectedIncomesCompanion.insert(
          amount: rupees * 100, categoryId: salary, note: note, date: now.add(Duration(days: days))));
    }
  }

  Future<void> people() async {
    Future<int> iou(IouKind k, String who, int rupees, DateTime d, String note, [DateTime? due]) =>
        db.into(db.ious).insert(IousCompanion.insert(
            kind: k, person: who, amount: rupees * 100, date: d, note: note, dueOn: Value(due)));
    final rohan = await iou(IouKind.lent, 'Rohan', 25000, on(19, 9), 'Laptop repair and rent', now.add(const Duration(days: 20)));
    await repo.addIouPayment(rohan, 1000000, on(22, 9));
    await iou(IouKind.lent, 'Meera', 6000, on(23, 20), 'Concert tickets');
    final uncle = await iou(IouKind.borrowed, 'Uncle Suresh', 60000, on(2, 6), 'For the car');
    for (final m in [6, 9, 12]) {
      await repo.addIouPayment(uncle, 2000000, on(m, 6));
    }
    await iou(IouKind.borrowed, 'Anita', 8000, on(23, 25), 'Shared trip', now.add(const Duration(days: 12)));
  }

  Future<void> goals() async {
    Future<int> goal(String name, GoalKind k, {int target = 0, int? cover, DateTime? by}) =>
        db.into(db.goals).insert(GoalsCompanion.insert(
            name: name, kind: k, target: target * 100, months: Value(cover), byDate: Value(by)));
    Future<void> put(int id, int rupees, int m, int day) async {
      if (past(on(m, day))) await repo.moveGoal(id, rupees * 100, on(m, day));
    }

    final safe = await goal('', GoalKind.emergency, cover: 6);
    await db.into(db.goalMoves).insert(
        GoalMovesCompanion.insert(goalId: safe, amount: 12000000, date: start, opening: const Value(true)));
    final trip = await goal('Family trip to Japan', GoalKind.saving, target: 350000, by: addMonths(now, 9));
    final bike = await goal('New bicycle', GoalKind.saving, target: 30000);
    for (var m = 0; m <= months; m++) {
      await put(safe, 10000, m, 2);
      if (m >= 10) await put(trip, 12000, m, 2);
      if (m >= 2 && m < 8) await put(bike, 5000, m, 2);
    }
    await put(safe, 60000, 23, 12);
    await put(trip, 40000, 23, 12);
  }

  Future<void> papers(int home) async {
    Future<Uint8List> page(String title, List<String> lines) => (pw.Document()
          ..addPage(pw.Page(
              build: (_) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                    pw.Text(title, style: const pw.TextStyle(fontSize: 26)),
                    pw.SizedBox(height: 20),
                    for (final l in lines) pw.Text(l, style: const pw.TextStyle(fontSize: 14, lineSpacing: 6)),
                    pw.SizedBox(height: 40),
                    pw.Text('SAMPLE FOR DEMONSTRATION ONLY', style: const pw.TextStyle(fontSize: 18)),
                  ]))))
        .save();
    for (final (name, kind, loan, expires, lines) in [
      ('Home loan agreement', PaperKind.loan, home, null, ['Lender: Sunrise Bank', 'Amount: Rs 42,00,000', 'Term: 240 months']),
      ('Car insurance policy', PaperKind.insurance, null, now.add(const Duration(days: 73)), ['Cover: comprehensive']),
      ('Washing machine warranty', PaperKind.warranty, null, now.add(const Duration(days: 12)), ['Term: 2 years']),
    ]) {
      final id = await db.into(db.papers).insert(PapersCompanion.insert(
          name: name,
          kind: kind,
          loanId: Value(loan),
          expiresOn: Value(expires),
          reminderDays: Value(expires == null ? '' : '15,3'),
          note: ''));
      await db.into(db.paperPages)
          .insert(PaperPagesCompanion.insert(paperId: id, pdf: true, bytes: await page(name, lines)));
    }
  }

  /// Totals of a second person, so the household page has something to add up.
  Future<void> family() => repo.saveFamily(FamilyFilesCompanion.insert(
      source: 'demo-partner',
      person: 'Priya',
      madeOn: now,
      data: jsonEncode({
        'family': 1,
        'source': 'demo-partner',
        'person': 'Priya',
        'madeOn': iso(now),
        'loans': <Object>[],
        'months': {
          for (var m = months - 12; m <= months; m++)
            iso(on(m, 1)).substring(0, 7): [7800000, between(31000, 46000, 100)],
        },
        'owned': 92000000,
        'otherDebt': 1240000,
      })));
}
