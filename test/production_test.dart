// Deleting many chats, answers without a model, the loan switch check, home
// loan tax, and what is free and what is Pro.
import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/chat_controller.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/pro_controller.dart';
import 'package:fintrack/controllers/settings_controller.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/theme/app_theme.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/utils/format.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/home_loan_tax.dart';
import 'package:fintrack/domain/loan_engine.dart';
import 'package:fintrack/domain/loan_switch.dart';
import 'package:fintrack/domain/pro_feature.dart';
import 'package:fintrack/services/ai_service.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/lock_service.dart';
import 'package:fintrack/services/plain_answers.dart';
import 'package:fintrack/services/platform_service.dart';
import 'package:fintrack/services/pro_memory.dart';
import 'package:fintrack/services/reminder_service.dart';
import 'package:fintrack/services/store_service.dart';
import 'package:fintrack/ui/chat_history_page.dart';
import 'package:fintrack/ui/chat_tab.dart';
import 'package:fintrack/ui/pro_page.dart';
import 'package:fintrack/ui/year_page.dart';
import 'package:flutter/material.dart' hide Column;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Value;

final now = dateOf(2026, 12, 29);

class NoReminders extends ReminderService {
  @override
  Future<bool> allowed() async => false;
  @override
  Future<void> sync(FinanceStore store, int hour) async {}
}

class FailingAi extends AiService {
  FailingAi(super.tools);
  int asked = 0;
  bool fail = false;
  @override
  bool get loaded => true;
  @override
  Stream<String> ask(String question,
      {String recent = '', required void Function(ToolResult) onLook}) async* {
    asked++;
    if (fail) throw StateError('no memory');
    yield 'From the AI.';
  }

  int? choice;
  @override
  Future<int?> pick(String question, List<String> options) async {
    asked++;
    return choice;
  }

  @override
  Future<void> unload() async {}
}

class FakeShop extends StoreService {
  Set<String>? has = {};
  final off = <String>{};
  final bought = <(String, String?)>[];
  @override
  bool? renews(String id) => !off.contains(id);
  @override
  Future<bool> buy(ProPlan plan, {String? replacing}) async {
    bought.add((plan.id, replacing));
    return true;
  }
  bool open = true;
  @override
  Future<bool> available() async => open;
  @override
  Future<Set<String>?> owned() async => has;
  @override
  Stream<BuyResult> get results => const Stream.empty();
  @override
  Future<List<ProPlan>> plans() async => const [
        ProPlan(AppConstants.proYearly, '₹599.00', trialDays: 14),
        ProPlan(AppConstants.proMonthly, '₹79.00'),
        ProPlan(AppConstants.proLifetime, '₹1,499.00'),
      ];
}

class FakeMemory extends ProMemory {
  FakeMemory([this.value]);
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String? v) async => value = v;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repository repo;
  late FinanceStore store;
  late ChatController chat;
  late FailingAi ai;
  var model = false;
  Future<void> settle() => Future.delayed(const Duration(milliseconds: 80));

  Future<void> addLoan(String name, int rupees, double rate, int months,
          {LoanCategory c = LoanCategory.home, DateTime? first, int paid = 0}) =>
      repo.saveLoan(
          LoansCompanion.insert(
              name: name,
              lender: 'Bank',
              category: c,
              method: InterestMethod.reducing,
              rest: InterestRest.monthly,
              principal: rupees * 100,
              rate: rate,
              startDate: addMonths(first ?? dateOf(2027, 1, 5), -1),
              firstEmi: first ?? dateOf(2027, 1, 5),
              tenure: months,
              reminderDays: ''),
          paidThrough: paid);

  Future<void> spend(String c, int rupees, DateTime d, [EntryKind k = EntryKind.expense]) =>
      repo.saveEntry(EntriesCompanion.insert(
          kind: k,
          amount: rupees * 100,
          categoryId: store.categories.firstWhere((x) => x.name == c && x.kind == k).id,
          date: d,
          note: ''));

  Future<void> start({bool withModel = false}) async {
    model = withModel;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel(AppConstants.channel),
        (c) async => c.method == 'aiFit' ? (model ? 'full' : null) : c.method == 'modelPath' && model ? '/m' : null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('app.fintrack/widget'), (c) async => null);
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
    store = FinanceStore(repo, clock: () => now)..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    ai = FailingAi(FinanceTools(store));
    chat = ChatController(ai, PlatformService(),
        SettingsController(store, PlatformService(), NoReminders(), LockService(), BackupService(repo)))
      ..onInit();
    await settle();
  }

  Future<void> end() async {
    chat.onClose();
    store.onClose();
    await db.close();
    Get.reset();
  }

  test('a small model only finds which question was meant', () async {
    await start(withModel: true);
    chat.size.value = AiSize.small;
    await addLoan('Home loan', 5000000, 8.5, 240);
    await settle();
    await chat.send('How much do I still owe on my loans?');
    expect(ai.asked, 0, reason: 'known without any model');
    ai.choice = PlainAnswers.known.indexOf('How much do I still owe on my loans?');
    await chat.send('kitna baki hai');
    expect(ai.asked, 1);
    expect(chat.messages.last.text, contains('Home loan'));
    ai.choice = null;
    await chat.send('sing me something');
    expect(chat.messages.last.text, AppStrings.plainUnknown);
    expect(chat.state.value, AiState.idle);
    await end();
  });

  group('switching', () {
    LoanTerms terms({double rate = 9, List<LoanEventInput> events = const []}) => LoanTerms(
        principal: 500000000,
        rate: rate,
        start: dateOf(2026, 12, 5),
        firstEmi: dateOf(2027, 1, 5),
        tenure: 240,
        events: events);
    LoanSwitch go(LoanTerms t, double rate, int charges, {SwitchKeep keep = SwitchKeep.emi, int? months}) =>
        LoanSwitch.of(t, LoanEngine.build(t, dateOf(2026, 12, 5)), dateOf(2026, 12, 5),
            rate: rate, charges: charges, keep: keep, months: months);

    test('figures agree with textbook sums', () {
      double emi(double p, double r, int n) {
        final i = r / 1200;
        var f = 1.0;
        for (var k = 0; k < n; k++) {
          f *= 1 + i;
        }
        return p * i * f / (f - 1);
      }

      final s = go(terms(), 8, 2500000, keep: SwitchKeep.endDate);
      final was = emi(5000000, 9, 240), now = emi(5000000, 8, 240);
      expect(s.emiBefore / 100, closeTo(was, 1));
      expect(s.emiAfter / 100, closeTo(now, 1));
      expect(s.interestSaved / 100, closeTo((was - now) * 240, 400));
      expect(s.net, s.interestSaved - 2500000);
      // Month by month until the interest saved passes the charges.
      var a = 5000000.0, b = 5000000.0, saved = 0.0, n = 0;
      while (saved < 25000) {
        saved += a * .09 / 12 - b * .08 / 12;
        a = a * (1 + .09 / 12) - was;
        b = b * (1 + .08 / 12) - now;
        n++;
      }
      expect(s.monthsToRecover, n);
    });

    test('a longer tenure can cost more at a lower rate', () {
      final old = terms(rate: 8.5);
      expect(go(old, 8.2, 0).worthIt, isTrue);
      final long = go(old, 8.2, 0, keep: SwitchKeep.newTenure, months: 360);
      expect(long.after.rows.length, closeTo(360, 1));
      expect(long.net, isNegative);
      expect(long.monthsToRecover, isNull);
    });

    test('charges above the saving are not worth it', () {
      final s = go(terms(), 8.95, 100000000);
      expect(s.interestSaved, isPositive);
      expect(s.worthIt, isFalse);
    });

    test('an ROI change still ahead stays with the old loan', () {
      final t = terms(events: [
        LoanEventInput(type: LoanEventType.rateChange, date: dateOf(2027, 6, 1), rate: 10)
      ]);
      expect(go(t, 8, 0).after.rows.last.rate, 8);
    });
  });

  test('home loan tax limits', () {
    HomeLoanTax t(int i, int top, int p, {bool let = false}) => HomeLoanTax(
        homeInterest: i * 100, topUpInterest: top * 100, principal: p * 100, letOut: let);
    expect(t(410000, 0, 90000).interestCounted, 20000000);
    expect(t(410000, 0, 90000).principalCounted, 9000000);
    expect(t(100000, 50000, 200000).interestCounted, 13000000);
    expect(t(100000, 50000, 200000).principalCounted, 15000000);
    expect(t(190000, 50000, 0).interestCounted, 20000000);
    expect(t(410000, 50000, 0, let: true).interestCounted, 46000000);
  });

  group('without a model', () {
    late PlainAnswers plain;
    setUp(() async {
      await start();
      plain = PlainAnswers(ai.tools);
      await addLoan('Home loan', 5000000, 8.5, 240);
      await addLoan('Car loan', 500000, 9.5, 60, c: LoanCategory.car);
      await spend('Salary', 120000, dateOf(2026, 12, 1), EntryKind.income);
      await spend('Food', 9000, dateOf(2026, 12, 10));
      await spend('Food', 4000, dateOf(2026, 11, 10));
      await repo.setBudget(store.categories.firstWhere((c) => c.name == 'Food').id, 600000);
      await settle();
    });
    tearDown(end);

    test('every question a small model may choose has an answer', () async {
      await repo.saveCard(CardsCompanion.insert(
          name: 'Card', opening: 0, openedOn: now, statementDay: 5, dueDay: 20, reminderDays: ''));
      await settle();
      for (final q in PlainAnswers.known) {
        expect(plain.answer(q)?.said, isNotNull, reason: q);
      }
    });

    LoanView loan(String n) => store.loans.firstWhere((l) => l.loan.name == n);

    test('answers the questions it offers, with the right figures', () {
      final home = loan('Home loan'), car = loan('Car loan');
      for (final (q, parts) in <(String, List<String>)>[
        ('Where did I overspend this month?', ['Food', '₹3,000']),
        ('I can pay ₹10,000 extra every month. Which loan should get it?', ['Car loan', '₹10,000']),
        ('What if I pay ₹5,000 extra every month?', ['Interest saved']),
        ('What if my home loan ROI goes to 9%?', ['Home loan', '9%', 'MORE interest']),
        ('What will I still owe in December 2028?', ['December 2028', 'Home loan', 'Car loan']),
        ('Compare my last 3 months', ['December 2026', 'October 2026']),
        ('How much can I safely spend this month?', ['income rules']),
        ('What if I prepay ₹1,00,000 once?', ['₹1,00,000', 'Home loan']),
        ('When will my car loan end?', [Fmt.monthYear(car.schedule.payoff!), 'Car loan']),
        ('how much interest is left on my home loan', [Fmt.money(home.schedule.interestAhead)]),
        ('What is my next EMI?', [Fmt.money(home.schedule.next!.emi), Fmt.money(car.schedule.next!.emi)]),
        ('How are my loans?', [Fmt.money(store.totalOwed)]),
        ('How much do I owe on my car loan in 2 years', ['December 2028', 'Car loan']),
        ('how much did I spend on food last month', ['₹4,000', 'Food', 'November 2026']),
        ('How much did I spend on food in November?', ['₹4,000']),
        ('how much did i earn this month', ['₹1,20,000']),
        ('should I switch my home loan to 7.5% for 25000?', ['Home loan', '7.5%', '₹25,000']),
        ('Can I transfer my car loan to another bank?', ['Which ROI']),
        ('which bills are due', ['₹0', 'Car loan EMI']),
        ('What is my net worth?', ['-₹55,00,000']),
        ('Who owes me money?', ['Nobody']),
        ('What about my credit cards?', ['not added a credit card']),
      ]) {
        final said = plain.answer(q)?.said;
        for (final p in parts) {
          expect(said, contains(p), reason: '$q\n$said');
        }
        expect(said, isNot(contains('null')), reason: q);
      }
      final carOnly = plain.answer('When will my car loan end?')!.said!;
      expect(carOnly, isNot(contains('Home loan')));
      final homeRate = plain.answer('What if my home loan ROI goes to 9%?')!.said!;
      expect(homeRate, isNot(contains('Car loan')));
    });

    test('says so when it does not understand', () {
      expect(plain.answer('tell me a joke'), isNull);
      expect(plain.answer('who won the match'), isNull);
    });

    test('chat works, keeps the answer and still adds entries', () async {
      expect(chat.plain, isTrue);
      await chat.send('When will my home loan end?');
      expect(chat.messages.last.text, contains('Home loan'));
      expect(chat.messages.last.extra.ai, isFalse);
      await chat.send('tell me a joke');
      expect(chat.messages.last.text, AppStrings.plainUnknown);
      expect(chat.messages.last.extra.next, isNotEmpty);
      await chat.send('50 train by cash');
      expect(chat.openDrafts, hasLength(1));
      expect(ai.asked, 0);
    });

    test('says how to begin with nothing entered', () async {
      for (final l in store.loans.toList()) {
        await repo.deleteLoan(l.loan.id);
      }
      await settle();
      for (final q in ['How are my loans?', 'should I switch to 8%', 'what if I prepay 1 lakh', 'If I pay 5000 extra every month']) {
        expect(plain.answer(q)!.said, AppStrings.plainNoLoan, reason: q);
      }
    });
  });

  group('with a model', () {
    setUp(() => start(withModel: true));
    tearDown(end);

    test('a failed AI answer falls back to the app', () async {
      await addLoan('Home loan', 5000000, 8.5, 240);
      await settle();
      ai.fail = true;
      await chat.send('When will my home loan end?');
      expect(chat.messages.last.failed, isFalse);
      expect(chat.messages.last.text, contains('Nov 2046').or(contains('Dec 2046')));
      await chat.send('tell me a joke');
      expect(chat.messages.last.failed, isTrue);
      expect(chat.state.value, AiState.idle);
      expect(store.settings['aiAnswers'], isNull);
    });

    test('free AI answers are counted by day', () async {
      Get.put(ProController(sells: true, shop: FakeShop(), memory: FakeMemory()));
      await settle();
      for (var i = 0; i < AppConstants.freeAnswersADay; i++) {
        await chat.send('question $i?');
        await settle();
      }
      expect(ai.asked, AppConstants.freeAnswersADay);
      await chat.send('tell me a joke');
      expect(ai.asked, AppConstants.freeAnswersADay);
      expect(chat.messages.last.text, AppStrings.answersUsed(AppConstants.freeAnswersADay));
      await repo.setSetting('aiAnswers', '2026-12-28 5');
      await settle();
      await chat.send('another?');
      expect(ai.asked, AppConstants.freeAnswersADay + 1);
    });
  });

  group('pro', () {
    setUp(start);
    tearDown(end);
    Future<ProController> pro(FakeShop shop, FakeMemory m, {bool sells = true}) async {
      final p = Get.put(ProController(sells: sells, shop: shop, memory: m));
      await settle();
      return p;
    }

    test('nothing is locked in a build that sells nothing', () async {
      final p = await pro(FakeShop(), FakeMemory(), sells: false);
      expect(ProFeature.values.every((f) => p.allows(f, store)), isTrue);
    });

    test('one loan and one card are free', () async {
      final p = await pro(FakeShop(), FakeMemory());
      expect(p.allows(ProFeature.loans, store), isTrue);
      expect(p.allows(ProFeature.loanSwitch, store), isFalse);
      await addLoan('Home loan', 5000000, 8.5, 240);
      await settle();
      expect(p.allows(ProFeature.loans, store), isFalse);
    });

    test('a purchase is remembered, and forgotten once Google says it ended', () async {
      final shop = FakeShop()..has = {AppConstants.proYearly}, m = FakeMemory();
      final p = await pro(shop, m);
      expect(p.isPro, isTrue);
      expect(m.value, startsWith(AppConstants.proYearly));
      shop.has = null;
      await p.refreshOwned();
      expect(p.isPro, isTrue);
      shop.has = {};
      await p.refreshOwned();
      expect(p.isPro, isFalse);
      expect(m.value, isNull);
    });

    test('without Google Play, a subscription is trusted for a while only', () async {
      final shop = FakeShop()..open = false;
      String kept(String id, int days) =>
          '$id ${Fmt.iso(today().subtract(Duration(days: days)))}';
      for (final (id, days, on) in [
        (AppConstants.proMonthly, 10, true),
        (AppConstants.proMonthly, 60, false),
        (AppConstants.proLifetime, 900, true),
      ]) {
        final p = await pro(shop, FakeMemory(kept(id, days)));
        expect(p.isPro, on, reason: '$id $days');
        await Get.delete<ProController>();
      }
    });

    test('a subscription is changed, never doubled', () async {
      final shop = FakeShop()..has = {AppConstants.proMonthly};
      final p = await pro(shop, FakeMemory());
      await p.loadPlans();
      expect(p.choices.map((c) => c.id), [AppConstants.proYearly, AppConstants.proLifetime]);
      expect(p.renews.value, isTrue);
      for (final c in p.choices) {
        await p.buy(c);
        p.buying.value = false;
      }
      expect(shop.bought, [
        (AppConstants.proYearly, AppConstants.proMonthly),
        (AppConstants.proLifetime, null),
      ]);
      shop.has = {AppConstants.proMonthly, AppConstants.proLifetime};
      await p.refreshOwned();
      expect(p.extraPlan.value, AppConstants.proMonthly);
      expect(p.choices, isEmpty);
      shop.off.add(AppConstants.proMonthly);
      await p.refreshOwned();
      expect(p.extraPlan.value, isNull);
    });

    test('a backup never carries Pro along', () async {
      await pro(FakeShop()..has = {AppConstants.proLifetime}, FakeMemory());
      expect('${await repo.dump()}', isNot(contains('fintrack_pro')));
    });
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    Future<void> show(WidgetTester t, Widget page) async {
      t.view.physicalSize = const Size(360, 740);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      Get.put(store);
      Get.put(chat);
      Get.put(chat.settings);
      await t.pumpWidget(GetMaterialApp(theme: theme, home: page));
      await t.pump(const Duration(milliseconds: 400));
      expect(t.takeException(), isNull);
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.runAsync(end);
      await t.pump(const Duration(seconds: 2));
    }

    testWidgets('select chats and delete them together, ${theme.brightness.name}', (t) async {
      await t.runAsync(() async {
        await start();
        for (var i = 0; i < 4; i++) {
          await repo.startChat('Chat $i', i + 1);
        }
        await settle();
      });
      await show(t, const ChatHistoryPage());
      await t.longPress(find.text('Chat 3'));
      await t.pump();
      await t.tap(find.text('Chat 1'));
      await t.pump();
      expect(find.text(AppStrings.selectedCount(2)), findsOneWidget);
      await t.tap(find.text(AppStrings.deleteCount(2)));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text(AppStrings.deleteChats(2)), findsOneWidget);
      await t.runAsync(() async {
        await t.tap(find.text(AppStrings.delete).last);
        await settle();
      });
      await t.pump(const Duration(milliseconds: 500));
      await t.runAsync(settle);
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Chat 3'), findsNothing);
      expect(find.text('Chat 1'), findsNothing);
      expect(find.text('Chat 2'), findsOneWidget);
      expect(find.text(AppStrings.chatHistory), findsOneWidget);
      await t.tap(find.bySemanticsLabel(AppStrings.selectChats).last);
      await t.pump();
      await t.tap(find.text(AppStrings.selectAll));
      await t.pump();
      expect(find.text(AppStrings.deleteCount(2)), findsOneWidget);
      expect(t.takeException(), isNull);
      await close(t);
    });

    testWidgets('the year page works out home loan tax, ${theme.brightness.name}', (t) async {
      await t.runAsync(() async {
        await start();
        await addLoan('Home loan', 9000000, 9, 240, first: dateOf(2026, 5, 5), paid: 8);
        await addLoan('Repairs', 1000000, 9, 120, c: LoanCategory.topUp, first: dateOf(2026, 5, 5), paid: 8);
        await addLoan('Car loan', 500000, 9, 60, c: LoanCategory.car, first: dateOf(2026, 5, 5), paid: 8);
        await settle();
      });
      final y = store.financialYear(2026), tax = y.homeLoanTax(letOut: false);
      final car = store.loans.firstWhere((l) => l.loan.name == 'Car loan').schedule;
      expect(tax.interest, y.interest - car.interestPaid);
      expect(tax.interestCounted, AppConstants.taxInterestLimit);
      await show(t, const YearPage());
      await t.scrollUntilVisible(find.text(AppStrings.taxCounts), 200,
          scrollable: find.byType(Scrollable).first);
      expect(find.text('₹2,00,000'), findsOneWidget);
      expect(t.takeException(), isNull);
      await close(t);
    });

    testWidgets('chat without a model, and the Pro page, ${theme.brightness.name}', (t) async {
      await t.runAsync(start);
      await show(t, const Scaffold(body: ChatTab()));
      expect(find.text(AppStrings.chatIntro), findsOneWidget);
      await t.runAsync(() async {
        Get.put(ProController(sells: true, shop: FakeShop(), memory: FakeMemory()));
        await settle();
      });
      Get.to(() => const ProPage(ProFeature.loanSwitch));
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      for (final s in [AppStrings.startTrial(14), '₹1,499.00']) {
        await t.scrollUntilVisible(find.text(s), 200,
            scrollable: find.byType(Scrollable).hitTestable().last);
      }
      expect(t.takeException(), isNull);
      await close(t);
    });
  }
}

extension on Matcher {
  Matcher or(Matcher other) => anyOf(this, other);
}
