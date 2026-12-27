// Opens every screen, sheet and dialog in both themes on a small phone with
// large text. Any overflow or build error fails the test.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/app.dart';
import 'package:fintrack/controllers/asset_controller.dart';
import 'package:fintrack/controllers/chat_controller.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/loan_controller.dart';
import 'package:fintrack/controllers/money_controller.dart';
import 'package:fintrack/controllers/settings_controller.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/core/widgets/overlays.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/services/ai_service.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:fintrack/services/finance_tools.dart';
import 'package:fintrack/services/lock_service.dart';
import 'package:fintrack/services/platform_service.dart';
import 'package:fintrack/services/reminder_service.dart';
import 'package:fintrack/ui/categories_page.dart';
import 'package:fintrack/ui/entry_sheet.dart';
import 'package:fintrack/ui/loan_event_sheet.dart';
import 'package:fintrack/ui/loan_form_page.dart';
import 'package:fintrack/ui/loan_page.dart';
import 'package:fintrack/ui/settings_page.dart';
import 'package:fintrack/ui/shell.dart';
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
  Future<void> sync(List<LoanView> loans, int hour) async {}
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
  for (final theme in ['light', 'dark']) {
    testWidgets('every screen, $theme', (t) async {
      t.view.physicalSize = const Size(360, 740);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearAllTestValues);
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel(AppConstants.channel),
          (c) async => c.method == 'supportsAi' ? true : c.method == 'modelPath' ? '/m' : null);

      final now = dateOf(2026, 12, 27);
      late AppDatabase db;
      await t.runAsync(() async {
        db = AppDatabase(NativeDatabase.memory());
        final repo = Repository(db);
        await repo.setSetting('theme', theme);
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
        final platform = PlatformService();
        final store = Get.put(FinanceStore(repo, clock: () => now));
        final settings = Get.put(SettingsController(
            store, platform, FakeReminders(), LockService(), BackupService(repo)));
        Get.put(LoanController(store));
        Get.put(MoneyController(store));
        Get.put(AssetController(store));
        Get.put(ChatController(AiService(FinanceTools(store)), platform, settings));
        if (!store.ready.value) await store.ready.stream.first;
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
      expect(find.text(AppStrings.confirmTitle), findsOneWidget);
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
      ]) {
        Get.to(() => page);
        await scan();
        await back();
      }
      for (final open in [
        openEntrySheet,
        () => openEntrySheet(editing: store.entries.first),
        for (final e in LoanEventType.values) () => openLoanEventSheet(store.loans.first, e),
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

      await t.pumpWidget(const SizedBox());
      Get.reset();
      await t.runAsync(db.close);
      await t.pump(const Duration(seconds: 2));
    });
  }
}
