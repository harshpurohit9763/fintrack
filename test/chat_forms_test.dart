// Forms opened from chat, suggested income rules, and answers without repeats.
import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/card_controller.dart';
import 'package:fintrack/controllers/chat_controller.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/iou_controller.dart';
import 'package:fintrack/controllers/loan_controller.dart';
import 'package:fintrack/controllers/money_controller.dart';
import 'package:fintrack/controllers/settings_controller.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/theme/app_theme.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/entry_draft.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/form_draft.dart';
import 'package:fintrack/domain/income_split.dart';
import 'package:fintrack/services/ai_service.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/lock_service.dart';
import 'package:fintrack/services/platform_service.dart';
import 'package:fintrack/services/reminder_service.dart';
import 'package:fintrack/ui/chat_tab.dart';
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

class ScriptedAi extends AiService {
  ScriptedAi(super.tools);
  final asked = <String>[];
  String tool = 'loans_today', reply = '';
  Map<String, dynamic> args = {};
  @override
  bool get loaded => true;
  @override
  Stream<String> ask(String question,
      {String recent = '', required void Function(ToolResult) onLook}) async* {
    asked.add(question);
    tools.question = question;
    onLook(tools.look(tool, args));
    yield reply;
  }

  @override
  Future<void> unload() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repository repo;
  late FinanceStore store;
  late ChatController chat;
  late ScriptedAi ai;
  Future<void> settle() => Future.delayed(const Duration(milliseconds: 80));

  setUp(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel(AppConstants.channel),
        (c) async => c.method == 'aiFit' ? 'full' : c.method == 'modelPath' ? '/m' : null);
    db = AppDatabase(NativeDatabase.memory());
    repo = Repository(db);
    store = FinanceStore(repo, clock: () => now)..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    ai = ScriptedAi(FinanceTools(store));
    chat = ChatController(ai, PlatformService(),
        SettingsController(store, PlatformService(), NoReminders(), LockService(), BackupService(repo)))
      ..onInit();
    await settle();
  });
  tearDown(() async {
    chat.onClose();
    store.onClose();
    await db.close();
    Get.reset();
  });

  Future<void> addLoan([String name = 'Home loan', int rupees = 5000000]) async {
    await repo.saveLoan(LoansCompanion.insert(
        name: name,
        lender: 'Bank',
        category: name == 'Car loan' ? LoanCategory.car : LoanCategory.home,
        method: InterestMethod.reducing,
        rest: InterestRest.monthly,
        principal: rupees * 100,
        rate: 8.3,
        startDate: dateOf(2026, 12, 5),
        firstEmi: dateOf(2027, 1, 5),
        tenure: 240,
        reminderDays: ''));
    await settle();
  }

  Future<void> spend(String icon, int rupees, DateTime on, [EntryKind k = EntryKind.expense]) =>
      repo.saveEntry(EntriesCompanion.insert(
          kind: k,
          amount: rupees * 100,
          categoryId: store.categories.firstWhere((c) => c.icon == icon && c.kind == k).id,
          date: on,
          note: ''));

  test('prepay or invest is told in the words of the app, not as advice from the AI', () async {
    await addLoan();
    ai
      ..tool = 'prepay_or_invest'
      ..args = {'amount': 10000, 'every_month': true}
      ..reply = 'Investing is better for you.';
    await chat.send('I have some spare cash, what now?');
    final m = chat.messages.last;
    expect(ai.asked, hasLength(1));
    expect(m.text, isNot(contains('better for you.')));
    expect(m.text, contains(AppStrings.sureOrNot));
    expect(m.extra.blocks, hasLength(1));
    expect(m.extra.next, isNotEmpty);
  });

  group('rules', () {
    List<SplitRule> rules() => SplitRule.decode(chat.messages.last.extra.forms.single.rules);

    test('asks for the income when it does not know it, then uses the answer', () async {
      await addLoan();
      await chat.send('Suggest income rules for me');
      expect(chat.messages.last.text, AppStrings.askIncome);
      await chat.send('100000');
      // ₹42,760 of 1,00,000 is 43%, rounded up so the EMI always fits.
      expect(rules().map((r) => (r.name, r.percent)),
          [('EMIs', 43.0), ('Daily needs', 23.0), ('Savings', 17.0)]);
      expect(store.entries, isEmpty);
      expect(store.splitRules, isEmpty);
      expect(ai.asked, isEmpty);
    });

    test('uses past income, bills and spending, and never gives out over 100%', () async {
      await addLoan();
      for (final m in [10, 11]) {
        await spend('salary', 120000, dateOf(2026, m, 1), EntryKind.income);
        await spend('bills', 6000, dateOf(2026, m, 5));
        await spend('food', 12000, dateOf(2026, m, 9));
      }
      await settle();
      await chat.send('generate a rule based on my loans and salary');
      expect(rules().map((r) => (r.name, r.percent)),
          [('EMIs', 36.0), ('Bills and rent', 5.0), ('Daily needs', 10.0), ('Savings', 20.0)]);
      expect(SplitRule.total(rules()), lessThanOrEqualTo(100));
      final all = [for (final r in rules()) ...r.categories];
      expect(all.length, all.toSet().length);

      final m = chat.messages.last;
      await chat.changeRules(m, 0, [for (final r in rules()) r.id == 4 ? r.copyWith(percent: 25) : r]);
      await chat.useRules(chat.messages.last, 0);
      await settle();
      expect(store.splitRules.map((r) => r.percent), [36.0, 5.0, 10.0, 25.0]);
      expect(chat.messages.last.extra.forms.single.state, DraftState.added);
      // Guilt-free money now follows them.
      await spend('salary', 120000, now, EntryKind.income);
      await settle();
      expect(store.incomeSplit.uses.map((u) => u.rule.name), contains('EMIs'));
    });

    test('says so when EMIs and bills leave nothing', () async {
      await addLoan();
      await chat.send('Suggest rules for 40000 income');
      expect(chat.messages.last.extra.forms, isEmpty);
      expect(chat.messages.last.text, contains('₹42,760'));
    });
  });

  test('the AI opens a form too, in the words of the app', () async {
    ai
      ..tool = 'add_entries'
      ..args = {'what': 'loan'}
      ..reply = 'I have added it!';
    await chat.send('the app should know about the money hdfc gave me for my car, all 5 lakh of it?');
    final m = chat.messages.last;
    expect(m.text, AppStrings.checkForms(1));
    expect((m.extra.forms.single.kind, m.extra.forms.single.amount), (FormKind.loan, 50000000));
    expect(store.loans, isEmpty);
  });

  test('answers do not repeat themselves, and stay on the loan asked about', () async {
    await addLoan();
    await addLoan('Car loan', 500000);
    ai.reply = 'It ends in **Dec 2046**.\n- **Rate:** The ROI on it is 8.3% today.\n'
        '- **Again:** The ROI on it is 8.3% today.\n\n### What to do next\n1. Track progress.';
    await chat.send('When will my home loan end?');
    expect(chat.messages.last.text,
        'It ends in **Dec 2046**.\n- **Rate:** The ROI on it is 8.3% today.');
    final looked = ai.tools.look('loans_today', {}).data;
    expect((looked['loans'] as List).map((l) => l['name']), ['Home loan']);
    await chat.send('And what is the interest left on my home loan?');
    expect(chat.messages.last.text, 'It ends in **Dec 2046**.');
    ai.tools.question = 'How are my loans?';
    expect(ai.tools.look('loans_today', {}).data['loans'], hasLength(2));
  });

  test('extra money goes to the best loan, unless one is named', () async {
    await addLoan();
    await addLoan('Car loan', 500000);
    Map<String, dynamic> plan(String q) =>
        (ai.tools..question = q).look('plan_monthly_extra', {'amount': 10000, 'loan': 'Home loan'}).data;
    expect(plan('Which of my home loan and car loan first?')['best_way'], isNotNull);
    expect(plan('What if I pay 10000 extra every month?')['best_way'], isNotNull);
    expect(plan('10000 extra every month on my home loan')['best_way'], isNull);
  });

  Widget app() {
    Get
      ..put(store)
      ..put(chat)
      ..put(MoneyController(store))
      ..put(LoanController(store))
      ..put(IouController(store))
      ..put(CardController(store));
    return GetMaterialApp(theme: AppTheme.light, home: const Scaffold(body: ChatTab()));
  }

  Future<void> go(WidgetTester t, [int n = 12]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 15)));
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> say(WidgetTester t, String s) async {
    await t.runAsync(() => chat.send(s));
    await go(t);
  }

  Future<void> save(WidgetTester t) async {
    final b = find.text(AppStrings.save).last;
    await t.ensureVisible(b);
    await t.pump();
    await t.tap(b);
    await go(t);
  }

  void phone(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.6;
    addTearDown(t.view.reset);
  }

  testWidgets('a loan typed in chat opens the loan form filled in, and saves once', (t) async {
    phone(t);
    await t.pumpWidget(app());
    await go(t);
    await say(t, 'Add home loan of 50 lakh from HDFC at 8.3% for 20 years started 5 Dec 2026');
    expect(find.text(AppStrings.addLoan), findsWidgets);
    expect(find.text('50,00,000'), findsOneWidget);
    expect(find.text('HDFC Bank'), findsWidgets);
    expect(store.entries, isEmpty);
    await save(t);
    expect(store.loans.single.loan.principal, 500000000);
    expect((store.loans.single.loan.rate, store.loans.single.loan.tenure), (8.3, 240));
    expect(store.loans.single.loan.firstEmi, dateOf(2027, 1, 5));
    expect(chat.messages.last.extra.forms.single.state, DraftState.added);
    expect(find.text(AppStrings.openForm), findsNothing);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('every other form opens filled in and saves', (t) async {
    phone(t);
    await t.runAsync(addLoan);
    await t.pumpWidget(app());
    await go(t);
    await say(t, 'lent 5000 to Rahul');
    await save(t);
    expect((store.ious.single.iou.person, store.ious.single.iou.amount), ('Rahul', 500000));
    await say(t, 'My flat is worth 80 lakh growing 6%');
    await save(t);
    expect((store.assets.single.value, store.assets.single.growth), (800000000, 6.0));
    await say(t, 'add wifi bill 999 every 3 months next due 10 Jan');
    await save(t);
    expect((store.recurrings.single.everyMonths, store.recurrings.single.nextDate),
        (3, dateOf(2027, 1, 10)));
    await say(t, 'My salary is 80000 per month');
    await save(t);
    expect(store.entries.single.amount, 8000000);
    expect(store.recurrings.where((r) => r.kind == EntryKind.income).single.everyMonths, 1);
    await say(t, 'add Regalia credit card, statement day 5, due day 20, owe 12000');
    await save(t);
    expect((store.cards.single.card.name, store.cards.single.card.dueDay), ('Regalia', 20));
    await say(t, 'I prepaid 50000 on home loan');
    await t.tap(find.text(AppStrings.effect(EmiEffect.changeTenure)).last);
    await go(t);
    await save(t);
    expect(store.loans.single.events.single.amount, 5000000);
    expect(chat.messages.expand((m) => m.extra.forms).every((f) => f.state == DraftState.added), isTrue);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('closing a form keeps its card, and a wrong card becomes a form', (t) async {
    phone(t);
    await t.pumpWidget(app());
    await go(t);
    await say(t, 'add a loan');
    Get.back();
    await go(t);
    expect(find.text(AppStrings.openForm), findsOneWidget);
    await t.runAsync(() => chat.closeForm(chat.messages.last, 0, DraftState.removed));
    await say(t, '500000 thing');
    await t.runAsync(() => chat.toForm(chat.messages.last, 0, FormKind.loan));
    await go(t);
    expect(find.text('5,00,000'), findsWidgets);
    expect(chat.openDrafts, isEmpty);
    Get.back();
    await go(t);
    expect(store.loans, isEmpty);
    expect(store.entries, isEmpty);
    await t.pump(const Duration(seconds: 4));
  });

  testWidgets('suggested rules can be changed before use', (t) async {
    phone(t);
    await t.pumpWidget(app());
    await go(t);
    await say(t, 'Suggest rules for 100000 income');
    expect(find.text(AppStrings.useRules), findsOneWidget);
    await t.tap(find.bySemanticsLabel(AppStrings.edit).last);
    await go(t);
    await t.enterText(find.byType(TextField).last, '95');
    await save(t);
    expect(find.textContaining('over 100%'), findsOneWidget);
    await t.enterText(find.byType(TextField).last, '10');
    await save(t);
    await t.tap(find.text(AppStrings.useRules));
    await go(t);
    expect(store.splitRules.last.percent, 10);
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 4));
  });
}
