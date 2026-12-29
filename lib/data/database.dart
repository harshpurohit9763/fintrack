import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../core/constants/app_constants.dart';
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

  /// The repeating prepayment this was paid under.
  IntColumn get planId =>
      integer().nullable().references(RepeatPrepays, #id, onDelete: KeyAction.setNull)();
}

/// Extra money the user means to pay on a loan again and again. Counted
/// nowhere until a payment is confirmed, when it turns into a loan event.
@DataClassName('RepeatPrepay')
class RepeatPrepays extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get loanId => integer().references(Loans, #id, onDelete: KeyAction.cascade)();

  /// What it was on [startedOn], before any yearly increase.
  IntColumn get amount => integer()();
  IntColumn get startedOn => integer().map(const DateConverter())();
  IntColumn get nextDate => integer().map(const DateConverter())();
  IntColumn get day => integer()();
  IntColumn get everyMonths => integer()();

  /// Null means until the loan ends.
  IntColumn get endsOn => integer().map(const DateConverter()).nullable()();

  /// Yearly increase in percent.
  RealColumn get stepUp => real().withDefault(const Constant(0))();
  TextColumn get effect => textEnum<EmiEffect>()();
  TextColumn get reminderDays => text()();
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

/// A credit card. What is owed is derived from entries paid with it.
@DataClassName('CreditCard')
class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  /// Owed on [openedOn], before the app started counting.
  IntColumn get opening => integer()();
  IntColumn get openedOn => integer().map(const DateConverter())();
  IntColumn get statementDay => integer()();
  IntColumn get dueDay => integer()();
  TextColumn get reminderDays => text()();
}

/// Bill payments. Never spending: the purchases already are.
class CardPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId => integer().references(Cards, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer()();
  IntColumn get date => integer().map(const DateConverter())();
}

/// Money lent or borrowed. Never income or spending.
@DataClassName('Iou')
class Ious extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<IouKind>()();
  TextColumn get person => text()();
  IntColumn get amount => integer()();
  IntColumn get date => integer().map(const DateConverter())();
  IntColumn get dueOn => integer().map(const DateConverter()).nullable()();
  TextColumn get note => text()();
}

class IouPayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get iouId => integer().references(Ious, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer()();
  IntColumn get date => integer().map(const DateConverter())();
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
  IntColumn get cardId =>
      integer().nullable().references(Cards, #id, onDelete: KeyAction.setNull)();

  /// The property a rent entry belongs to.
  IntColumn get assetId =>
      integer().nullable().references(Assets, #id, onDelete: KeyAction.setNull)();

  /// The repeating entry this came from. Its estimate is read from these.
  IntColumn get recurringId =>
      integer().nullable().references(Recurrings, #id, onDelete: KeyAction.setNull)();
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
  IntColumn get cardId =>
      integer().nullable().references(Cards, #id, onDelete: KeyAction.setNull)();
  IntColumn get assetId =>
      integer().nullable().references(Assets, #id, onDelete: KeyAction.setNull)();
  TextColumn get reminderDays => text().withDefault(const Constant(''))();

  /// Months between two of them: 1, 2, 3, 6 or 12.
  IntColumn get everyMonths => integer().withDefault(const Constant(1))();

  /// The amount differs each time, as with an electricity bill.
  BoolColumn get varies => boolean().withDefault(const Constant(false))();

  /// Last paid before the app had an entry for it. Later payments are entries.
  IntColumn get lastPaid => integer().map(const DateConverter()).nullable()();

  /// When the latest known bill was made.
  IntColumn get billedOn => integer().map(const DateConverter()).nullable()();
}

/// Income that has not come yet. Counted nowhere until it is received, when
/// it turns into an entry and leaves this table.
@DataClassName('ExpectedIncome')
class ExpectedIncomes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get amount => integer()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  TextColumn get note => text()();
  IntColumn get date => integer().map(const DateConverter())();
}

@DataClassName('ChatThread')
class ChatThreads extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();

  /// Of the latest message, in milliseconds.
  IntColumn get at => integer()();
}

@DataClassName('ChatLine')
class ChatLines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get threadId =>
      integer().references(ChatThreads, #id, onDelete: KeyAction.cascade)();
  BoolColumn get mine => boolean()();
  TextColumn get body => text()();

  /// Charts, follow-up questions and entry cards, as JSON.
  TextColumn get extra => text().withDefault(const Constant(''))();
}

class Assets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get type => textEnum<AssetType>()();
  IntColumn get value => integer()();
  IntColumn get valuedOn => integer().map(const DateConverter())();
  RealColumn get growth => real()();
  TextColumn get note => text()();
  IntColumn get loanId =>
      integer().nullable().references(Loans, #id, onDelete: KeyAction.setNull)();
}

/// Money being saved up for something. What is in it is the sum of its moves.
class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<GoalKind>()();

  /// Zero while [months] decides it.
  IntColumn get target => integer()();

  /// For an emergency fund: how many months of usual costs it should cover.
  IntColumn get months => integer().nullable()();
  IntColumn get byDate => integer().map(const DateConverter()).nullable()();
}

/// Money put into a goal, or taken out when negative. Never spending: it is
/// still the user's.
class GoalMoves extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get goalId => integer().references(Goals, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer()();
  IntColumn get date => integer().map(const DateConverter())();

  /// Saved before the app knew the goal, so not out of any month's income.
  BoolColumn get opening => boolean().withDefault(const Constant(false))();
}

/// A loan paper, a warranty card, a policy. Its pages live in [PaperPages].
class Papers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind => textEnum<PaperKind>()();
  IntColumn get loanId =>
      integer().nullable().references(Loans, #id, onDelete: KeyAction.setNull)();
  IntColumn get assetId =>
      integer().nullable().references(Assets, #id, onDelete: KeyAction.setNull)();
  IntColumn get expiresOn => integer().map(const DateConverter()).nullable()();
  TextColumn get reminderDays => text().withDefault(const Constant(''))();
  TextColumn get note => text()();
}

/// One photo or PDF file, inside the encrypted database like everything else.
class PaperPages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get paperId => integer().references(Papers, #id, onDelete: KeyAction.cascade)();
  BoolColumn get pdf => boolean()();
  BlobColumn get bytes => blob()();
}

/// One bank statement that was read.
class Statements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get importedOn => integer().map(const DateConverter())();
}

/// Every statement line the user has decided about, so the same line in a
/// later statement is recognised and never offered as new.
class StatementRows extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get statementId =>
      integer().references(Statements, #id, onDelete: KeyAction.cascade)();
  TextColumn get print => text().unique()();
  IntColumn get date => integer().map(const DateConverter())();

  /// Money in is positive, money out negative.
  IntColumn get amount => integer()();
  TextColumn get narration => text()();
  TextColumn get state => textEnum<StatementRowState>()();
  IntColumn get entryId =>
      integer().nullable().references(Entries, #id, onDelete: KeyAction.setNull)();

  /// What else this line changed, as JSON, so it can be taken back.
  TextColumn get undo => text().withDefault(const Constant(''))();
}

/// What a family member shared as a file. Only ever shown next to the user's
/// own figures. A newer file from the same person replaces the old one.
@DataClassName('FamilyFile')
class FamilyFiles extends Table {
  TextColumn get source => text()();
  TextColumn get person => text()();
  IntColumn get madeOn => integer().map(const DateConverter())();
  TextColumn get data => text()();
  @override
  Set<Column> get primaryKey => {source};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [
  Loans,
  RepeatPrepays,
  LoanEvents,
  LoanPayments,
  Categories,
  Cards,
  CardPayments,
  Ious,
  IouPayments,
  Entries,
  Recurrings,
  ExpectedIncomes,
  ChatThreads,
  ChatLines,
  Assets,
  Goals,
  GoalMoves,
  Papers,
  PaperPages,
  Statements,
  StatementRows,
  FamilyFiles,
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
        // A reminder button can write while the app is open.
        raw.execute('PRAGMA busy_timeout = 5000');
      }));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await batch((b) => b.insertAll(categories, defaultCategories));
        },
        // One transaction: an interrupted update leaves the old data as it was.
        onUpgrade: (m, from, to) => transaction(() async {
          if (from < 2) {
            for (final t in <TableInfo>[cards, cardPayments, ious, iouPayments]) {
              await m.createTable(t);
            }
            await m.addColumn(assets, assets.loanId);
            await m.addColumn(entries, entries.cardId);
            await m.addColumn(entries, entries.assetId);
            await m.addColumn(recurrings, recurrings.cardId);
            await m.addColumn(recurrings, recurrings.assetId);
            await m.addColumn(recurrings, recurrings.reminderDays);
            await remindOldBills();
          }
          if (from < 3) {
            await m.addColumn(recurrings, recurrings.everyMonths);
            await m.addColumn(recurrings, recurrings.varies);
            await m.addColumn(entries, entries.recurringId);
            await linkOldBills();
          }
          if (from < 4) {
            for (final t in <TableInfo>[expectedIncomes, chatThreads, chatLines]) {
              await m.createTable(t);
            }
            await m.addColumn(recurrings, recurrings.lastPaid);
            await m.addColumn(recurrings, recurrings.billedOn);
            await addOneTimeIncome();
          }
          if (from < 5) {
            await m.createTable(repeatPrepays);
            await m.addColumn(loanEvents, loanEvents.planId);
          }
          if (from < 6) {
            for (final t in <TableInfo>[
              goals,
              goalMoves,
              papers,
              paperPages,
              statements,
              statementRows,
              familyFiles,
            ]) {
              await m.createTable(t);
            }
          }
        }),
        beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
      );

  /// Built in since version 4.
  Future<void> addOneTimeIncome() => into(categories).insert(oneTimeIncome);

  /// Repeating expenses from version 1 had no reminders to choose.
  Future<void> remindOldBills() => customStatement(
      "UPDATE recurrings SET reminder_days = '${AppConstants.defaultBillReminders}' "
      "WHERE kind = 'expense'");

  /// Before version 3 nothing tied an entry to the repeating entry it came
  /// from, and bills had no sign that their amount changes.
  Future<void> linkOldBills() async {
    await customStatement('UPDATE entries SET recurring_id = (SELECT r.id FROM recurrings r '
        'WHERE r.kind = entries.kind AND r.category_id = entries.category_id '
        "AND r.note <> '' AND lower(r.note) = lower(entries.note) LIMIT 1)");
    await customStatement("UPDATE recurrings SET varies = 1 WHERE kind = 'expense' "
        "AND category_id IN (SELECT id FROM categories WHERE locked = 1 AND icon = 'bills')");
  }
}
