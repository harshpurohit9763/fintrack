import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../core/utils/dates.dart';
import '../domain/enums.dart';
import 'seed.dart';

part 'database.g.dart';

/// Calendar date stored as whole days, so it never depends on a time zone.
class DateConverter extends TypeConverter<DateTime, int> {
  const DateConverter();
  @override
  DateTime fromSql(int v) => DateTime.utc(1970, 1, 1 + v);
  @override
  int toSql(DateTime v) => daysBetween(DateTime.utc(1970), v.asDate);
}

class Loans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get lender => text()();
  TextColumn get category => textEnum<LoanCategory>()();
  TextColumn get method => textEnum<InterestMethod>()();
  TextColumn get rest => textEnum<InterestRest>()();
  IntColumn get principal => integer()();
  RealColumn get rate => real()();
  IntColumn get startDate => integer().map(const DateConverter())();
  IntColumn get firstEmi => integer().map(const DateConverter())();
  IntColumn get tenure => integer()();
  IntColumn get emiOverride => integer().nullable()();
  @ReferenceName('topUps')
  IntColumn get parentId =>
      integer().nullable().references(Loans, #id, onDelete: KeyAction.setNull)();

  /// Comma separated days before the due date.
  TextColumn get reminderDays => text()();
}

class LoanEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get loanId => integer().references(Loans, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => textEnum<LoanEventType>()();
  IntColumn get date => integer().map(const DateConverter())();
  IntColumn get amount => integer().withDefault(const Constant(0))();
  RealColumn get rate => real().withDefault(const Constant(0))();
  TextColumn get effect => textEnum<EmiEffect>()();
  IntColumn get newEmi => integer().nullable()();
}

class LoanPayments extends Table {
  IntColumn get loanId => integer().references(Loans, #id, onDelete: KeyAction.cascade)();
  IntColumn get number => integer()();
  IntColumn get paidOn => integer().map(const DateConverter()).nullable()();
  IntColumn get amount => integer().nullable()();
  @override
  Set<Column> get primaryKey => {loanId, number};
}

@DataClassName('Category')
class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<EntryKind>()();
  TextColumn get icon => text()();
  BoolColumn get locked => boolean().withDefault(const Constant(false))();
  IntColumn get budget => integer().nullable()();
}

@DataClassName('Entry')
class Entries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<EntryKind>()();
  IntColumn get amount => integer()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  IntColumn get date => integer().map(const DateConverter())();
  TextColumn get note => text()();
  TextColumn get mode => textEnum<PaymentMode>().nullable()();
}

@DataClassName('Recurring')
class Recurrings extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<EntryKind>()();
  IntColumn get amount => integer()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  TextColumn get note => text()();
  TextColumn get mode => textEnum<PaymentMode>().nullable()();
  IntColumn get day => integer()();
  IntColumn get nextDate => integer().map(const DateConverter())();
}

class Assets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<AssetType>()();
  IntColumn get value => integer()();
  IntColumn get valuedOn => integer().map(const DateConverter())();
  RealColumn get growth => real()();
  TextColumn get note => text()();
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  Loans,
  LoanEvents,
  LoanPayments,
  Categories,
  Entries,
  Recurrings,
  Assets,
  Settings,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens the encrypted file. Refuses to run on a build without a cipher.
  factory AppDatabase.encrypted(File file, String hexKey) =>
      AppDatabase(NativeDatabase.createInBackground(file, setup: (raw) {
        if (raw.select('PRAGMA cipher').isEmpty) {
          throw StateError('SQLite was built without encryption');
        }
        raw.execute("PRAGMA key = '$hexKey'");
        raw.select('SELECT count(*) FROM sqlite_master');
      }));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await batch((b) => b.insertAll(categories, defaultCategories));
        },
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );
}
