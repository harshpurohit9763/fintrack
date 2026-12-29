// Opens every screen, sheet and dialog in both themes on a small phone with
// large text. Any overflow or build error fails the test.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/app.dart';
import 'package:fintrack/controllers/asset_controller.dart';
import 'package:fintrack/controllers/card_controller.dart';
import 'package:fintrack/controllers/chat_controller.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/iou_controller.dart';
import 'package:fintrack/controllers/loan_controller.dart';
import 'package:fintrack/controllers/money_controller.dart';
import 'package:fintrack/controllers/prefs.dart';
import 'package:fintrack/controllers/settings_controller.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/lang.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/widgets/overlays.dart';
import 'package:fintrack/data/database.dart' hide PaperPage;
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/domain/income_split.dart';
import 'package:fintrack/services/ai_service.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/lock_service.dart';
import 'package:fintrack/services/platform_service.dart';
import 'package:fintrack/services/reminder_service.dart';
import 'package:fintrack/ui/assets_tab.dart';
import 'package:fintrack/ui/bills_page.dart';
import 'package:fintrack/ui/cards_page.dart';
import 'package:fintrack/ui/categories_page.dart';
import 'package:fintrack/domain/entry_draft.dart';
import 'package:fintrack/domain/reply.dart';
import 'package:fintrack/ui/chat_history_page.dart';
import 'package:fintrack/ui/draft_card.dart';
import 'package:fintrack/ui/entry_sheet.dart';
import 'package:fintrack/ui/expected_page.dart';
import 'package:fintrack/ui/iou_page.dart';
import 'package:fintrack/ui/loan_event_sheet.dart';
import 'package:fintrack/ui/loan_form_page.dart';
import 'package:fintrack/ui/loan_page.dart';
import 'package:fintrack/ui/planner_page.dart';
import 'package:fintrack/ui/prepay_form.dart';
import 'package:fintrack/ui/property_page.dart';
import 'package:fintrack/ui/quick_sheet.dart';
import 'package:fintrack/ui/recurring_sheet.dart';
import 'package:fintrack/ui/settings_page.dart';
import 'package:fintrack/ui/shell.dart';
import 'package:fintrack/ui/split_page.dart';
import 'package:fintrack/ui/year_page.dart';
import 'package:fintrack/ui/about_page.dart';
import 'package:fintrack/domain/pro_feature.dart';
import 'package:fintrack/services/family_share.dart';
import 'package:fintrack/ui/debt_free_page.dart';
import 'package:fintrack/ui/family_page.dart';
import 'package:fintrack/ui/goals_page.dart';
import 'package:fintrack/ui/invest_page.dart';
import 'package:fintrack/ui/papers_page.dart';
import 'package:fintrack/ui/pro_page.dart';
import 'package:fintrack/ui/statement_page.dart';
import 'package:fintrack/ui/welcome_page.dart';
import 'package:fintrack/ui/yearly_page.dart';
import 'package:fintrack/ui/switch_page.dart';
import 'package:flutter/material.dart' hide Column;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Value;

class FakeReminders extends ReminderService {
  @override
  Future<void> openLaunchReminder() async {}
  @override
  Future<bool> allowed() async => false;
  @override
  Future<void> sync(FinanceStore store, int hour) async {}
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final (family, files) in [
      ('Roboto', ['roboto-regular', 'roboto-medium', 'roboto-bold']),
      ('RobotoCondensed', ['robotocondensed-regular', 'robotocondensed-bold']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(rootBundle.load('assets/fonts/$f.ttf'));
      }
      await loader.load();
    }
  });
  for (final (theme, language) in [('light', 'en'), ('dark', 'en'), ('light', 'hi'), ('light', 'ta'), ('light', 'de')]) {
    testWidgets('every screen, $theme, $language', (t) async {
      addTearDown(() => Lang.use(Lang.english));
      t.view.physicalSize = const Size(360, 740);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel(AppConstants.channel),
          (c) async => switch (c.method) {
                'aiFit' => 'full',
                'modelPath' => '/m',
                'openFile' => Uint8List.fromList(utf8.encode('Date,Narration,Debit,Credit,Balance\n'
                    '20/12/2026,UPI/DR/612345678901/A SHOP WITH A LONG NAME/YESB/x@ybl,450.00,,9550.00\n'
                    '27/12/2026,DINNER,1450.50,,8099.50\n28/12/2026,ATM WDL,500.00,,7599.50\n'
                    '29/12/2026,ODD ONE,100.00,,1.00\n')),
                _ => null,
              });

      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('app.fintrack/widget'), (c) async => null);

      final now = dateOf(2026, 12, 27);
      late AppDatabase db;
      await t.runAsync(() async {
        db = AppDatabase(NativeDatabase.memory());
        final repo = Repository(db);
        await repo.setSetting('theme', theme);
        await repo.setSetting('language', language);
        await repo.saveLoan(
            LoansCompanion.insert(
                name: 'Home loan',
                lender: 'A bank with a long name',
                category: LoanCategory.home,
                method: InterestMethod.reducing,
                rest: InterestRest.monthly,
                principal: 500000000,
                rate: 8.5,
                startDate: dateOf(2025, 12, 5),
                firstEmi: dateOf(2026, 1, 5),
                tenure: 240,
                reminderDays: '7'),
            paidThrough: 11);
        await repo.addEvent(LoanEventsCompanion.insert(
            loanId: 1,
            type: LoanEventType.rateChange,
            date: dateOf(2026, 8, 20),
            effect: EmiEffect.changeEmi,
            rate: const Value(9)));
        await repo.saveEntry(EntriesCompanion.insert(
            kind: EntryKind.income, amount: 12000000, categoryId: 13, date: now, note: ''));
        await repo.saveEntry(EntriesCompanion.insert(
            kind: EntryKind.expense, amount: 145050, categoryId: 1, date: now, note: 'Dinner'));
        await repo.setBudget(1, 100000);
        await repo.saveSplitRules(const [
          SplitRule(id: 1, name: 'EMIs', percent: 10, emis: true),
          SplitRule(id: 2, name: 'Savings and other long goals', percent: 20),
          SplitRule(id: 3, name: 'Home', percent: 12.5, categories: {1, 2, 4, 5}, coverFrom: 2),
        ]);
        await repo.addRecurring(RecurringsCompanion.insert(
            kind: EntryKind.expense,
            amount: 1500000,
            categoryId: 4,
            note: 'Rent',
            day: 5,
            nextDate: dateOf(2026, 12, 5)));
        await repo.saveAsset(AssetsCompanion.insert(
            name: '1 RK home',
            type: AssetType.property,
            value: 250000000,
            valuedOn: now,
            growth: 5,
            note: ''));
        await repo.saveCard(CardsCompanion.insert(
            name: 'My credit card',
            opening: 1234500,
            openedOn: dateOf(2026, 11, 1),
            statementDay: 5,
            dueDay: 20,
            reminderDays: '1'));
        await repo.addCardPayment(1, 50000, now);
        await repo.saveEntry(EntriesCompanion.insert(
            kind: EntryKind.expense,
            amount: 99900,
            categoryId: 2,
            date: now,
            note: 'Big Bazaar',
            mode: const Value(PaymentMode.creditCard),
            cardId: const Value(1)));
        await repo.saveEntry(EntriesCompanion.insert(
            kind: EntryKind.income, amount: 12000000, categoryId: 13, date: now, note: ''));
        await repo.saveEntry(EntriesCompanion.insert(
            kind: EntryKind.income, amount: 2000000, categoryId: 14, date: now, note: ''));
        await repo.addRecurring(RecurringsCompanion.insert(
            kind: EntryKind.expense,
            amount: 99900,
            categoryId: 5,
            note: 'Internet',
            day: 30,
            nextDate: dateOf(2026, 12, 30),
            everyMonths: const Value(3),
            varies: const Value(true)));
        await repo.saveGoal(
            GoalsCompanion.insert(
                name: '', kind: GoalKind.emergency, target: 0, months: const Value(6)),
            opening: 5000000,
            on: now);
        await repo.saveGoal(
            GoalsCompanion.insert(
                name: 'A new phone for the whole family',
                kind: GoalKind.saving,
                target: 6000000,
                byDate: Value(dateOf(2027, 6, 1))),
            opening: 1000000,
            on: now);
        await repo.addRecurring(RecurringsCompanion.insert(
            kind: EntryKind.expense,
            amount: 1800000,
            categoryId: 5,
            note: 'Car insurance',
            day: 9,
            nextDate: dateOf(2027, 3, 9),
            everyMonths: const Value(12)));
        await repo.savePaper(
            PapersCompanion.insert(
                name: 'Sanction letter',
                kind: PaperKind.loan,
                loanId: const Value(1),
                expiresOn: Value(dateOf(2026, 12, 1)),
                reminderDays: const Value('7'),
                note: 'In the blue folder'),
            add: [
              (
                pdf: false,
                bytes: base64Decode(
                    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==')
              )
            ]);
        await repo.saveStatement('Bank account, 1 Nov 2026 to 30 Nov 2026', now, []);
        await repo.saveFamily(FamilyFilesCompanion.insert(
            source: 'x',
            person: 'Asha',
            madeOn: dateOf(2026, 12, 20),
            data: FamilyShare(
                source: 'x',
                person: 'Asha',
                madeOn: dateOf(2026, 12, 20),
                owned: 900000000,
                otherDebt: 100000,
                months: const {'2026-12': (9000000, 4000000)},
                loans: [
                  FamilyLoan(
                      name: 'Our flat',
                      lender: 'Bank with a long name',
                      principal: 500000000,
                      start: dateOf(2025, 12, 5),
                      left: 480000000,
                      rate: 9)
                ]).encode()));
        await repo.saveIou(IousCompanion.insert(
            kind: IouKind.lent,
            person: 'Ravi',
            amount: 1000000,
            date: now,
            dueOn: Value(dateOf(2027, 1, 5)),
            note: 'Trip'));
        await repo.addIouPayment(1, 100000, now);
        for (final (m, d) in [(12, 20), (12, 30), (1, 5)]) {
          await repo.saveExpected(ExpectedIncomesCompanion.insert(
              amount: 500000,
              categoryId: 15,
              note: 'Reimbursement from my company',
              date: dateOf(m == 1 ? 2027 : 2026, m, d)));
        }
        for (final (d, end) in [(20, null), (30, null), (1, dateOf(2026, 12, 10))]) {
          await repo.saveRepeatPrepay(RepeatPrepaysCompanion.insert(
              loanId: 1,
              amount: 1000000,
              startedOn: dateOf(2025, 12, d),
              nextDate: dateOf(2026, 12, end == null ? d : 11),
              day: d,
              everyMonths: 1,
              endsOn: Value(end),
              stepUp: const Value(7.5),
              effect: EmiEffect.changeTenure,
              reminderDays: '1,0'));
        }
        await repo.settleRepeatPrepay(
            (await repo.repeatPrepays().first).firstWhere((p) => p.day == 20),
            dateOf(2026, 12, 21),
            amount: 1000000);
        final platform = PlatformService();
        final store = Get.put(FinanceStore(repo, clock: () => now));
        final settings = Get.put(SettingsController(
            store, platform, FakeReminders(), LockService(), BackupService(repo)));
        Get.put(LoanController(store));
        Get.put(MoneyController(store));
        Get.put(AssetController(store));
        Get.put(CardController(store));
        Get.put(IouController(store));
        Get.put(ChatController(AiService(FinanceTools(store)), platform, settings));
        if (!store.ready.value) await store.ready.stream.first;
        // One answer of every kind, with its charts, and cards in every state.
        final tools = FinanceTools(store)..question = '50 train, 45000 emi, 325 credit card bill, 99 xyz by cash, 900 salary';
        final thread = await repo.startChat('A chat', 1);
        await repo.addChatLine(thread, 'Which loan first?', 1, mine: true);
        for (final (n, a) in <(String, Map<String, dynamic>)>[
          ('plan_monthly_extra', {'amount': 10000}),
          ('simulate_prepayment', {'amount': 100000}),
          ('simulate_rate_change', {'new_rate': 9.5}),
          ('month_summary', {}),
          ('compare_months', {}),
          ('loan_balance_in_month', {'month': '2030-12'}),
          ('check_loan_switch', {'new_rate': 8.0, 'charges': 25000}),
          ('add_entries', {}),
        ]) {
          final r = tools.look(n, a);
          expect(r.data['error'], isNull, reason: n);
          await repo.addChatLine(
              thread,
              '### A heading\n**Bold** start\n\n- **One:** first\n* two\n  - inner\n1. three\n\n*done* and **open',
              2,
              extra: ReplyExtra(blocks: r.blocks, next: r.next, drafts: [
                for (final (i, d) in r.drafts.indexed)
                  d.withState(DraftState.values[i.clamp(0, 4) % 3])
              ]).encode());
        }
        final chat = Get.find<ChatController>();
        while (chat.messages.length < 9) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          if (chat.messages.length < 9) await chat.openThread(thread);
        }
      });
      final store = Get.find<FinanceStore>();

      Future<void> settle() async {
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 60));
        }
        expect(t.takeException(), isNull);
      }

      Future<void> scan() async {
        await settle();
        final list = find.byType(Scrollable).hitTestable();
        for (var i = 0; i < 8 && list.evaluate().isNotEmpty; i++) {
          await t.drag(list.last, const Offset(0, -500), warnIfMissed: false);
          await settle();
        }
      }

      Future<void> back() async {
        Navigator.of(Get.key.currentContext!).pop();
        await settle();
      }

      Shell.tab.value = 0;
      await t.pumpWidget(const FinTrackApp());
      await settle();
      await t.scrollUntilVisible(find.text(AppStrings.confirmTitle), 200,
          scrollable: find.byType(Scrollable).hitTestable().first);
      for (var i = 0; i < 5; i++) {
        Shell.tab.value = i;
        await scan();
      }
      for (final page in [
        const LoanFormPage(),
        LoanFormPage(editing: store.loans.first),
        const LoanPage(1),
        const SettingsPage(),
        const CategoriesPage(),
        const CardsPage(),
        const CardPage(1),
        const IouPage(),
        const PlannerPage(),
        const PropertyPage(1),
        const YearPage(),
        const SplitPage(),
        const BillsPage(),
        const ExpectedPage(),
        const ChatHistoryPage(),
        const SwitchPage(),
        const ProPage(),
        const ProPage(ProFeature.family),
        const GoalsPage(),
        const DebtFreePage(),
        const YearlyPage(),
        const InvestPage(),
        const PapersPage(),
        const PaperPage(1),
        const StatementsPage(),
        const FamilyPage(),
        const AboutPage(),
        const PrivacyPage(),
        const LicencesPage(),
      ]) {
        Get.to(() => page);
        await scan();
        await back();
      }
      Get.to(() => const StatementsPage());
      await settle();
      await t.runAsync(() async {
        await t.tap(find.text(AppStrings.chooseStatement));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await scan();
      expect(find.text(AppStrings.saveLines(1)), findsOneWidget);
      await t.scrollUntilVisible(find.text('Dinner'), -300,
          scrollable: find
              .descendant(of: find.byType(StatementsPage), matching: find.byType(Scrollable))
              .first);
      await t.tap(find.text('Dinner'));
      await scan();
      expect(find.text(AppStrings.whatToDo), findsOneWidget);
      await back();
      await back();
      for (final open in [
        () => t.tap(find.text(AppStrings.getStarted)),
        for (var i = 0; i < 4; i++) () => t.tap(find.text(AppStrings.goOn)),
      ]) {
        if (find.byType(WelcomePage).evaluate().isEmpty) {
          Get.to(() => const WelcomePage());
          await scan();
        }
        await open();
        await scan();
        await t.pump(const Duration(seconds: 3));
        await settle();
      }
      expect(find.text(AppStrings.welcomeStart), findsOneWidget);
      await back();
      Get.to(() => const PlannerPage());
      await settle();
      await t.tap(find.text(AppStrings.repeatingKind));
      await scan();
      expect(find.text(AppStrings.startPlan), findsOneWidget);
      await back();
      Get.to(() => const LoanFormPage());
      await settle();
      await t.scrollUntilVisible(find.text(AppStrings.alsoExtra), 300,
          scrollable: find
              .descendant(of: find.byType(LoanFormPage), matching: find.byType(Scrollable))
              .first);
      await t.tap(find.text(AppStrings.alsoExtra));
      await scan();
      expect(find.text(AppStrings.remindExtra), findsOneWidget);
      await back();
      for (final open in [
        openEntrySheet,
        () => openEntrySheet(editing: store.entries.first),
        () => openEntrySheet(expecting: store.expected.first),
        () => openEntrySheet(kind: EntryKind.income, later: true),
        for (final k in DraftKind.values)
          () => openDraftSheet(store, EntryDraft(kind: k, amount: 100, date: now), (_) {}, (_) {}),
        openCardSheet,
        openRecurringSheet,
        () => openQuickSheet(unlock: () async => true),
        openSplitRule,
        openGoalForm,
        () => openGoalForm(editing: store.goals.first),
        () => openGoal(store.goals.last.goal.id),
        openPaperForm,
        () => openPaperForm(editing: store.papers.first),
        openBackupSheet,
        () => openSplitRule(store.splitRules.last),
        () => openCardSheet(store.cards.first.card),
        () => openCardPayment(store.cards.first),
        () => openIou(1),
        () => openRecurringSheet(store.recurrings.first),
        openAssetSheet,
        for (final e in LoanEventType.values) () => openLoanEventSheet(store.loans.first, e),
        () => openLoanEventSheet(store.loans.first, LoanEventType.prepayment,
            amount: 1000000, repeating: true),
        () => openRepeatPrepaySheet(store.loans.first, store.loans.first.prepays.last),
        () => AppOverlay.date(title: 'Date', initial: now, first: dateOf(2020, 1, 1), last: now),
        () => AppOverlay.confirm(title: 'T', body: 'B', action: AppStrings.delete, danger: true),
      ]) {
        open();
        await scan();
        await back();
      }
      AppOverlay.toast(AppStrings.saved);
      await settle();
      expect(find.text(AppStrings.saved), findsOneWidget);
      await t.pump(const Duration(seconds: 4));
      await settle();

      // Deleting everything does not bring the welcome back.
      await t.runAsync(() async {
        for (final l in store.loans.toList()) {
          await store.repo.deleteLoan(l.loan.id);
        }
        for (final a in store.assets.toList()) {
          await store.repo.deleteAsset(a.id);
        }
        for (final e in store.entries.toList()) {
          await store.repo.deleteEntry(e.id);
        }
        while (!store.needsWelcome) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await settle();
      expect(find.byType(WelcomePage), findsNothing);
      expect(find.byType(Shell), findsOneWidget);

      await t.pumpWidget(const SizedBox());
      Get.reset();
      await t.runAsync(db.close);
      await t.pump(const Duration(seconds: 2));
    });
  }
}
