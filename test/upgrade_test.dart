// Data and backups from version 1 must open unchanged in this version.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:fintrack/controllers/finance_store.dart';
import 'package:fintrack/core/utils/dates.dart';
import 'package:fintrack/data/database.dart';
import 'package:fintrack/data/repository.dart';
import 'package:fintrack/services/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

const rows = [
  "INSERT INTO categories VALUES (1,'Food','expense','food',1,500000),(2,'Rent received','income','rent',1,NULL)",
  "INSERT INTO loans VALUES (1,'Home loan','My bank','home','reducing','monthly',500000000,8.5,20427,20458,240,NULL,NULL,'7,1,0')",
  "INSERT INTO loan_events VALUES (1,1,'prepayment',20600,10000000,0,'changeTenure',NULL)",
  "INSERT INTO loan_payments VALUES (1,1,NULL,NULL),(1,2,20490,NULL)",
  "INSERT INTO entries VALUES (1,'expense',45050,1,20800,'Dinner','creditCard'),(2,'income',1500000,2,20800,'',NULL)",
  "INSERT INTO recurrings VALUES (1,'expense',99900,1,'Internet','upi',5,20823),(2,'income',1500000,2,'',NULL,1,20819)",
  "INSERT INTO assets VALUES (1,'1 RK home','property',250000000,20800,5,'')",
  "INSERT INTO settings VALUES ('theme','dark')",
];

void oldDatabase(raw.Database db) {
  for (final s in File('test/fixtures/schema_v1.sql').readAsStringSync().split(';\n')) {
    if (s.trim().isNotEmpty) db.execute(s);
  }
  rows.forEach(db.execute);
  db.execute('PRAGMA user_version = 1');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> check(Repository repo) async {
    final store = FinanceStore(repo, clock: () => dateOf(2026, 12, 27))..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    final l = store.loans.single;
    expect(l.schedule.rows.first.emi, 4339100);
    expect(l.schedule.paidCount, 2);
    expect(l.events.length, 1);
    expect(store.entries.map((e) => e.amount), containsAll([45050, 1500000]));
    expect(store.entries.every((e) => e.cardId == null && e.assetId == null), isTrue);
    expect(store.recurrings.firstWhere((r) => r.id == 1).reminderDays, '1,0');
    expect(store.recurrings.firstWhere((r) => r.id == 2).reminderDays, '');
    expect(store.assets.single.loanId, isNull);
    expect(store.category(1)!.budget, 500000);
    expect(store.settings['theme'], 'dark');
    expect(store.cards, isEmpty);
    // The new tables and columns take writes.
    await repo.saveCard(CardsCompanion.insert(
        name: 'Card',
        opening: 0,
        openedOn: dateOf(2026, 12, 1),
        statementDay: 5,
        dueDay: 20,
        reminderDays: ''));
    await repo.linkRent(2, 1);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(store.unlinkedRent, 0);
    expect(store.cards.length, 1);
    store.onClose();
  }

  test('a version 1 database is upgraded with nothing lost', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: oldDatabase));
    await check(Repository(db));
    final bad = await db.customSelect('PRAGMA foreign_key_check').get();
    expect(bad, isEmpty);
    await db.close();
  });

  const v2rows = [
    "INSERT INTO categories (id,name,kind,icon,locked) VALUES (1,'Bills','expense','bills',1),(2,'Food','expense','food',1)",
    "INSERT INTO recurrings (id,kind,amount,category_id,note,day,next_date) VALUES (1,'expense',99900,1,'Internet',5,20823),(2,'expense',45000,2,'Swiggy',27,20845)",
    "INSERT INTO entries (id,kind,amount,category_id,date,note) VALUES (1,'expense',120000,1,20790,'internet'),(2,'expense',45000,2,20800,'Swiggy'),(3,'expense',500,2,20800,'')",
    "INSERT INTO settings VALUES ('splitRules','[{\"id\":1,\"name\":\"Home\",\"percent\":10.0,\"emis\":false,\"categories\":[1]}]')",
  ];
  void version2(raw.Database db) {
    for (final s in File('test/fixtures/schema_v2.sql').readAsStringSync().split(';\n')) {
      if (s.trim().isNotEmpty) db.execute(s);
    }
    v2rows.forEach(db.execute);
    db.execute('PRAGMA user_version = 2');
  }

  Future<void> checkV2(Repository repo) async {
    final store = FinanceStore(repo, clock: () => dateOf(2026, 12, 27))..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    Recurring r(int id) => store.recurrings.firstWhere((x) => x.id == id);
    expect((r(1).varies, r(1).everyMonths, store.estimate(r(1))), (true, 1, 120000));
    expect((r(2).varies, r(2).everyMonths, r(2).amount), (false, 1, 45000));
    expect({for (final e in store.entries) e.id: e.recurringId}, {1: 1, 2: 2, 3: null});
    expect((store.splitRules.single.name, store.splitRules.single.coverFrom), ('Home', null));
    store.onClose();
  }

  test('a version 2 database is upgraded with nothing lost', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: version2));
    await checkV2(Repository(db));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    await db.close();
  });

  test('a version 2 backup restores', () async {
    final v2 = raw.sqlite3.openInMemory();
    version2(v2);
    final tables = {
      for (final t in v2.select("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"))
        t['name'] as String: [
          for (final r in v2.select('SELECT * FROM ${t['name']}')) Map<String, Object?>.from(r)
        ]
    };
    v2.close();
    final file =
        await BackupService.seal(jsonEncode({'schema': 2, 'tables': tables}), 'correct horse');
    final db = AppDatabase(NativeDatabase.memory());
    await BackupService(Repository(db)).import(file, 'correct horse');
    await checkV2(Repository(db));
    await db.close();
  });

  const v3rows = [
    "INSERT INTO categories (id,name,kind,icon,locked) VALUES (1,'Bills','expense','bills',1),(2,'Salary','income','salary',1)",
    "INSERT INTO recurrings (id,kind,amount,category_id,note,day,next_date,every_months,varies) VALUES (1,'expense',99900,1,'Gas',5,20823,2,1)",
    "INSERT INTO entries (id,kind,amount,category_id,date,note,recurring_id) VALUES (1,'expense',120000,1,20790,'Gas',1)",
  ];
  void version3(raw.Database db) {
    for (final s in File('test/fixtures/schema_v3.sql').readAsStringSync().split(';\n')) {
      if (s.trim().isNotEmpty) db.execute(s);
    }
    v3rows.forEach(db.execute);
    db.execute('PRAGMA user_version = 3');
  }

  Future<void> checkV3(Repository repo) async {
    final store = FinanceStore(repo, clock: () => dateOf(2026, 12, 27))..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    final r = store.recurrings.single;
    expect((r.everyMonths, r.varies, r.lastPaid, r.billedOn), (2, true, null, null));
    expect(store.lastPaid(r), store.entries.single.date);
    expect(store.categories.where(store.isOneTime).length, 1);
    expect(store.expected, isEmpty);
    store.onClose();
  }

  test('a version 3 database is upgraded with nothing lost', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: version3));
    await checkV3(Repository(db));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    await db.close();
  });

  test('a version 3 backup restores', () async {
    final v3 = raw.sqlite3.openInMemory();
    version3(v3);
    final tables = {
      for (final t in v3.select("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"))
        t['name'] as String: [
          for (final r in v3.select('SELECT * FROM ${t['name']}')) Map<String, Object?>.from(r)
        ]
    };
    v3.close();
    final file =
        await BackupService.seal(jsonEncode({'schema': 3, 'tables': tables}), 'correct horse');
    final db = AppDatabase(NativeDatabase.memory());
    await BackupService(Repository(db)).import(file, 'correct horse');
    await checkV3(Repository(db));
    await db.close();
  });

  void version4(raw.Database db) {
    for (final s in File('test/fixtures/schema_v4.sql').readAsStringSync().split(';\n')) {
      if (s.trim().isNotEmpty) db.execute(s);
    }
    for (final s in [
      "INSERT INTO categories (id,name,kind,icon,locked) VALUES (1,'Bills','expense','bills',1)",
      rows[1],
      rows[2],
      rows[3],
      "INSERT INTO expected_incomes (id,amount,category_id,note,date) VALUES (1,500,1,'x',20830)",
    ]) {
      db.execute(s);
    }
    db.execute('PRAGMA user_version = 4');
  }

  Future<void> checkV4(Repository repo) async {
    final store = FinanceStore(repo, clock: () => dateOf(2026, 12, 27))..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    final l = store.loans.single;
    expect((l.events.single.amount, l.events.single.planId), (10000000, null));
    expect((l.prepays.length, l.forecast), (0, null));
    expect(store.expected.length, 1);
    store.onClose();
  }

  test('a version 4 database and backup keep everything', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: version4));
    await checkV4(Repository(db));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    await db.close();

    final v4 = raw.sqlite3.openInMemory();
    version4(v4);
    final tables = {
      for (final t in v4.select("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"))
        t['name'] as String: [
          for (final r in v4.select('SELECT * FROM ${t['name']}')) Map<String, Object?>.from(r)
        ]
    };
    v4.close();
    final file =
        await BackupService.seal(jsonEncode({'schema': 4, 'tables': tables}), 'correct horse');
    final fresh = AppDatabase(NativeDatabase.memory());
    await BackupService(Repository(fresh)).import(file, 'correct horse');
    await checkV4(Repository(fresh));
    await fresh.close();
  });

  void version5(raw.Database db) {
    for (final s in File('test/fixtures/schema_v5.sql').readAsStringSync().split(';\n')) {
      if (s.trim().isNotEmpty) db.execute(s);
    }
    for (final s in [
      "INSERT INTO categories (id,name,kind,icon,locked) VALUES (1,'Bills','expense','bills',1)",
      rows[1],
      "INSERT INTO loan_events (id,loan_id,type,date,amount,effect) VALUES (1,1,'prepayment',20600,10000000,'changeTenure')",
      rows[3],
      "INSERT INTO expected_incomes (id,amount,category_id,note,date) VALUES (1,500,1,'x',20830)",
    ]) {
      db.execute(s);
    }
    db.execute('PRAGMA user_version = 5');
  }

  Future<void> checkV5(Repository repo) async {
    final store = FinanceStore(repo, clock: () => dateOf(2026, 12, 27))..onInit();
    if (!store.ready.value) await store.ready.stream.first;
    final l = store.loans.single;
    expect((l.events.single.amount, l.events.single.planId), (10000000, null));
    expect((l.prepays.length, l.forecast), (0, null));
    expect(store.expected.length, 1);
    store.onClose();
  }

  test('a version 5 database and backup keep everything', () async {
    final db = AppDatabase(NativeDatabase.memory(setup: version5));
    await checkV5(Repository(db));
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    await db.close();

    final v5 = raw.sqlite3.openInMemory();
    version5(v5);
    final tables = {
      for (final t in v5.select("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'"))
        t['name'] as String: [
          for (final r in v5.select('SELECT * FROM ${t['name']}')) Map<String, Object?>.from(r)
        ]
    };
    v5.close();
    final file =
        await BackupService.seal(jsonEncode({'schema': 5, 'tables': tables}), 'correct horse');
    final fresh = AppDatabase(NativeDatabase.memory());
    await BackupService(Repository(fresh)).import(file, 'correct horse');
    await checkV5(Repository(fresh));
    await fresh.close();
  });

  test('an upgraded database has the same schema as a new one', () async {
    Future<Map<String, Set<String>>> shape(AppDatabase db) async => {
          for (final t in db.allTables)
            t.actualTableName: {
              for (final r in await db
                  .customSelect('PRAGMA table_info(${t.actualTableName})')
                  .get())
                '${r.data['name']} ${r.data['type']} ${r.data['notnull']} ${r.data['dflt_value']}'
            }
        };
    final old = AppDatabase(NativeDatabase.memory(setup: oldDatabase));
    final fresh = AppDatabase(NativeDatabase.memory());
    final now = await shape(fresh);
    expect(await shape(old), now);
    final two = AppDatabase(NativeDatabase.memory(setup: version2));
    expect(await shape(two), now);
    await two.close();
    final three = AppDatabase(NativeDatabase.memory(setup: version3));
    expect(await shape(three), now);
    await three.close();
    final four = AppDatabase(NativeDatabase.memory(setup: version4));
    expect(await shape(four), now);
    await four.close();
    final five = AppDatabase(NativeDatabase.memory(setup: version5));
    expect(await shape(five), now);
    await five.close();
    await old.close();
    await fresh.close();
  });

  test('a version 1 backup restores', () async {
    final v1 = raw.sqlite3.openInMemory();
    oldDatabase(v1);
    final tables = {
      for (final t in ['categories', 'loans', 'loan_events', 'loan_payments', 'entries', 'recurrings', 'assets', 'settings'])
        t: [for (final r in v1.select('SELECT * FROM $t')) Map<String, Object?>.from(r)]
    };
    v1.close();
    final file =
        await BackupService.seal(jsonEncode({'schema': 1, 'tables': tables}), 'correct horse');
    final db = AppDatabase(NativeDatabase.memory());
    await BackupService(Repository(db)).import(file, 'correct horse');
    await check(Repository(db));
    await db.close();
  });
}
