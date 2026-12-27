import 'package:drift/drift.dart';

import '../domain/enums.dart';
import 'database.dart';

/// The only class that writes to the database.
class Repository {
  Repository(this.db);
  final AppDatabase db;

  Stream<List<Loan>> loans() => db.select(db.loans).watch();
  Stream<List<LoanEvent>> events() =>
      (db.select(db.loanEvents)..orderBy([(t) => OrderingTerm(expression: t.date)])).watch();
  Stream<List<LoanPayment>> payments() => db.select(db.loanPayments).watch();
  Stream<List<Category>> categories() => db.select(db.categories).watch();
  Stream<List<Entry>> entries() => (db.select(db.entries)
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
      .watch();
  Stream<List<Recurring>> recurrings() =>
      (db.select(db.recurrings)..orderBy([(t) => OrderingTerm(expression: t.nextDate)])).watch();
  Stream<List<Asset>> assets() => db.select(db.assets).watch();
  Stream<Map<String, String>> settings() =>
      db.select(db.settings).watch().map((r) => {for (final s in r) s.key: s.value});

  /// Inserts or updates a loan. [paidThrough] marks EMIs 1..n paid on time.
  Future<int> saveLoan(LoansCompanion c, {int paidThrough = 0}) => db.transaction(() async {
        final int id;
        if (c.id.present) {
          id = c.id.value;
          await (db.update(db.loans)..where((t) => t.id.equals(id))).write(c);
        } else {
          id = await db.into(db.loans).insert(c);
          await db.batch((b) => b.insertAll(db.loanPayments, [
                for (var i = 1; i <= paidThrough; i++)
                  LoanPaymentsCompanion.insert(loanId: id, number: i),
              ]));
        }
        return id;
      });

  Future<void> deleteLoan(int id) =>
      (db.delete(db.loans)..where((t) => t.id.equals(id))).go();

  Future<void> addEvent(LoanEventsCompanion c) => db.into(db.loanEvents).insert(c);
  Future<void> deleteEvent(int id) =>
      (db.delete(db.loanEvents)..where((t) => t.id.equals(id))).go();

  Future<void> setPayment(int loanId, int number, {DateTime? paidOn, int? amount}) =>
      db.into(db.loanPayments).insertOnConflictUpdate(LoanPaymentsCompanion.insert(
          loanId: loanId, number: number, paidOn: Value(paidOn), amount: Value(amount)));
  Future<void> clearPayment(int loanId, int number) => (db.delete(db.loanPayments)
        ..where((t) => t.loanId.equals(loanId) & t.number.equals(number)))
      .go();

  Future<void> saveEntry(EntriesCompanion c) => c.id.present
      ? (db.update(db.entries)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.entries).insert(c);
  Future<void> deleteEntry(int id) =>
      (db.delete(db.entries)..where((t) => t.id.equals(id))).go();

  Future<void> addCategory(String name, String icon) => db.into(db.categories).insert(
      CategoriesCompanion.insert(name: name, kind: EntryKind.expense, icon: icon));
  Future<void> editCategory(int id, String name, String icon) => (db.update(db.categories)
        ..where((t) => t.id.equals(id) & t.locked.equals(false)))
      .write(CategoriesCompanion(name: Value(name), icon: Value(icon)));
  Future<void> setBudget(int id, int? paise) =>
      (db.update(db.categories)..where((t) => t.id.equals(id)))
          .write(CategoriesCompanion(budget: Value(paise)));

  /// Moves everything to [moveTo] first, so no entry is ever lost.
  Future<void> deleteCategory(int id, int moveTo) => db.transaction(() async {
        await (db.update(db.entries)..where((t) => t.categoryId.equals(id)))
            .write(EntriesCompanion(categoryId: Value(moveTo)));
        await (db.update(db.recurrings)..where((t) => t.categoryId.equals(id)))
            .write(RecurringsCompanion(categoryId: Value(moveTo)));
        await (db.delete(db.categories)
              ..where((t) => t.id.equals(id) & t.locked.equals(false)))
            .go();
      });

  Future<void> addRecurring(RecurringsCompanion c) => db.into(db.recurrings).insert(c);
  Future<void> deleteRecurring(int id) =>
      (db.delete(db.recurrings)..where((t) => t.id.equals(id))).go();

  /// Moves a repeating entry on, recording it first unless it was skipped.
  Future<void> settleRecurring(Recurring r, DateTime next, {required bool record}) =>
      db.transaction(() async {
        if (record) {
          await db.into(db.entries).insert(EntriesCompanion.insert(
              kind: r.kind,
              amount: r.amount,
              categoryId: r.categoryId,
              date: r.nextDate,
              note: r.note,
              mode: Value(r.mode)));
        }
        await (db.update(db.recurrings)..where((t) => t.id.equals(r.id)))
            .write(RecurringsCompanion(nextDate: Value(next)));
      });

  Future<void> saveAsset(AssetsCompanion c) => c.id.present
      ? (db.update(db.assets)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.assets).insert(c);
  Future<void> deleteAsset(int id) =>
      (db.delete(db.assets)..where((t) => t.id.equals(id))).go();

  Future<void> setSetting(String key, String value) => db
      .into(db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  /// Parents before children, so a restore satisfies the foreign keys.
  List<TableInfo> get _tables => [
        db.categories,
        db.loans,
        db.loanEvents,
        db.loanPayments,
        db.entries,
        db.recurrings,
        db.assets,
        db.settings,
      ];

  Future<Map<String, dynamic>> dump() async => {
        for (final t in _tables)
          t.actualTableName: [
            for (final r in await db.customSelect('SELECT * FROM ${t.actualTableName}').get())
              r.data
          ],
      };

  /// Replaces everything in one transaction: a bad file changes nothing.
  Future<void> restore(Map<String, dynamic> data) async {
    await db.transaction(() async {
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in _tables.reversed) {
        await db.customStatement('DELETE FROM ${t.actualTableName}');
      }
      for (final t in _tables) {
        final cols = t.$columns.map((c) => c.name).toList();
        for (final row in data[t.actualTableName] as List) {
          await db.customInsert(
            'INSERT INTO ${t.actualTableName} (${cols.join(',')}) '
            'VALUES (${List.filled(cols.length, '?').join(',')})',
            variables: [for (final c in cols) Variable((row as Map)[c])],
          );
        }
      }
    });
    db.markTablesUpdated(_tables);
  }
}
