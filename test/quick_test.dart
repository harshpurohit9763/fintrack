// The pop-up form opened from the home-screen widget.
import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/card_controller.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/controllers/money_controller.dart';
import 'package:fintrack/core/constants/app_strings.dart';
import 'package:fintrack/core/theme/app_theme.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/domain/enums.dart';
import 'package:fintrack/services/outside_sync.dart';
import 'package:fintrack/ui/quick_sheet.dart';
import 'package:flutter/material.dart' hide Column;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart' hide Value;

void main() {
  final now = dateOf(2026, 12, 27);
  late AppDatabase db;
  late FinanceStore store;
  Map? sent;

  Future<void> open(WidgetTester t, {bool lock = false}) async {
    t.view.physicalSize = const Size(400, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('app.fintrack/widget'), (c) async {
      sent = c.arguments as Map?;
      return null;
    });
    await t.runAsync(() async {
      db = AppDatabase(NativeDatabase.memory());
      final repo = Repository(db);
      await repo.setSetting('lock', lock ? '1' : '0');
      await repo.setSetting('widget', '1');
      await repo.saveEntry(EntriesCompanion.insert(
          kind: EntryKind.expense, amount: 45000, categoryId: 1, date: now, note: 'Swiggy'));
      for (final (name, day) in [('Light', 20), ('Gas', 25)]) {
        await repo.addRecurring(RecurringsCompanion.insert(
            kind: EntryKind.expense,
            amount: 150000,
            categoryId: 5,
            note: name,
            day: day,
            nextDate: dateOf(2026, 12, day),
            varies: const Value(true)));
      }
      store = Get.put(FinanceStore(repo, clock: () => now));
      Get.put(MoneyController(store));
      Get.put(CardController(store));
      if (!store.ready.value) await store.ready.stream.first;
    });
    await t.pumpWidget(GetMaterialApp(theme: AppTheme.light, home: const SizedBox.expand()));
  }

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(t.takeException(), isNull);
  }

  Future<void> close(WidgetTester t) async {
    await t.pump(const Duration(seconds: 4));
    await settle(t);
    await t.pumpWidget(const SizedBox());
    Get.reset();
    await t.runAsync(db.close);
    await t.pump(const Duration(seconds: 2));
  }

  Future<void> press(WidgetTester t, String text) async {
    await t.tap(find.text(text).last);
    await settle(t);
  }

  testWidgets('an expense is saved and the sheet closes', (t) async {
    await open(t);
    bool? saved;
    openQuickSheet(unlock: () async => fail('not locked'))
        .then((v) => saved = v);
    await settle(t);
    expect(find.text(AppStrings.repeats), findsNothing);
    expect(find.text(AppStrings.paidBy), findsNothing);
    await press(t, AppStrings.moreOptions);
    expect(find.text(AppStrings.paidBy), findsOneWidget);
    await t.enterText(find.byType(EditableText).at(0), '120');
    await t.enterText(find.byType(EditableText).at(1), 'Swi');
    await settle(t);
    expect(find.text('Swiggy'), findsOneWidget);
    await press(t, 'Swiggy');
    await press(t, AppStrings.save);
    expect(saved, isTrue);
    expect(store.entries.map((e) => e.amount), containsAll([45000, 12000]));
    expect(find.text(AppStrings.quickAdd), findsNothing);
    await close(t);
  });

  testWidgets('switching to income keeps the amount', (t) async {
    await open(t);
    openQuickSheet(unlock: () async => true);
    await settle(t);
    await t.enterText(find.byType(EditableText).at(0), '60000');
    await press(t, AppStrings.income);
    await press(t, 'Salary');
    await press(t, AppStrings.save);
    final e = store.entries.firstWhere((e) => e.kind == EntryKind.income);
    expect((e.amount, store.category(e.categoryId)!.name), (6000000, 'Salary'));
    await close(t);
  });

  testWidgets('locked: entries can be added but nothing recorded is shown', (t) async {
    await open(t, lock: true);
    var allow = false, asked = 0;
    Future<bool> unlock() async {
      asked++;
      return allow;
    }

    openQuickSheet(unlock: unlock);
    await settle(t);
    await t.enterText(find.byType(EditableText).at(0), '450');
    await t.enterText(find.byType(EditableText).at(1), 'Swi');
    await settle(t);
    expect(find.text('Swiggy'), findsNothing);
    await press(t, 'Food');
    await press(t, AppStrings.save);
    expect(find.text(AppStrings.duplicatePrivate), findsOneWidget);
    expect(find.textContaining('Swiggy'), findsNothing);
    await press(t, AppStrings.cancel);

    await press(t, AppStrings.bill);
    expect((asked, find.text('Light').evaluate().length), (1, 0));
    allow = true;
    await press(t, AppStrings.bill);
    expect(find.text('Light'), findsOneWidget);
    Navigator.of(Get.context!).popUntil((r) => r.isFirst);
    await settle(t);
    await close(t);
  });

  testWidgets('bills stay open until the last one due is entered', (t) async {
    await open(t);
    bool? saved;
    openQuickSheet(unlock: () async => true).then((v) => saved = v);
    await settle(t);
    await press(t, AppStrings.bill);
    for (final (n, amount) in [(1, '2100'), (2, '900')]) {
      await t.tap(find.text(AppStrings.enterBill).first);
      await settle(t);
      await t.enterText(find.byType(EditableText).last, amount);
      await press(t, AppStrings.save);
      // The closing delay starts from a database event, so it runs in real time.
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
      await settle(t);
      expect(find.text(AppStrings.quickAdd), n == 1 ? findsOneWidget : findsNothing);
    }
    expect(saved, isTrue);
    expect(store.toConfirm, isEmpty);
    expect(store.entries.where((e) => e.recurringId != null).map((e) => e.amount),
        unorderedEquals([210000, 90000]));

    await t.runAsync(() => syncOutside(store.repo));
    expect(sent!['spent'], isNotEmpty);
    await close(t);
  });
}
