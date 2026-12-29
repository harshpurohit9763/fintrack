import 'package:drift/drift.dart';

import '../core/utils/dates.dart';
import '../domain/enums.dart';
import '../domain/income_split.dart';
import 'database.dart';

/// The only class that writes to the database.
class Repository {
  Repository(this.db);
  final AppDatabase db;

  Stream<List<Loan>> loans() => db.select(db.loans).watch();
  Stream<List<LoanEvent>> events() =>
      (db.select(db.loanEvents)..orderBy([(t) => OrderingTerm(expression: t.date)])).watch();
  Stream<List<RepeatPrepay>> repeatPrepays() =>
      (db.select(db.repeatPrepays)..orderBy([(t) => OrderingTerm(expression: t.nextDate)])).watch();
  Stream<List<LoanPayment>> payments() => db.select(db.loanPayments).watch();
  Stream<List<Category>> categories() => db.select(db.categories).watch();
  Stream<List<Entry>> entries() => (db.select(db.entries)
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
      .watch();
  Stream<List<Recurring>> recurrings() =>
      (db.select(db.recurrings)..orderBy([(t) => OrderingTerm(expression: t.nextDate)])).watch();
  Stream<List<CreditCard>> cards() => db.select(db.cards).watch();
  Stream<List<CardPayment>> cardPayments() => (db.select(db.cardPayments)
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
      .watch();
  Stream<List<Iou>> ious() =>
      (db.select(db.ious)..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();
  Stream<List<IouPayment>> iouPayments() => (db.select(db.iouPayments)
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
      .watch();
  Stream<List<ExpectedIncome>> expected() => (db.select(db.expectedIncomes)
        ..orderBy([(t) => OrderingTerm(expression: t.date), (t) => OrderingTerm(expression: t.id)]))
      .watch();
  Stream<List<ChatThread>> chats() => (db.select(db.chatThreads)
        ..orderBy([(t) => OrderingTerm.desc(t.at), (t) => OrderingTerm.desc(t.id)]))
      .watch();
  Future<List<ChatLine>> chatLines(int threadId) => (db.select(db.chatLines)
        ..where((t) => t.threadId.equals(threadId))
        ..orderBy([(t) => OrderingTerm(expression: t.id)]))
      .get();
  Stream<List<Asset>> assets() => db.select(db.assets).watch();
  Stream<Map<String, String>> settings() =>
      db.select(db.settings).watch().map((r) => {for (final s in r) s.key: s.value});

  /// Inserts or updates a loan. [paidThrough] marks EMIs 1..n paid on time.
  /// [prepay] builds the repeating prepayment a new loan starts with.
  Future<int> saveLoan(LoansCompanion c,
          {int paidThrough = 0, RepeatPrepaysCompanion Function(int loanId)? prepay}) => db.transaction(() async {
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
          if (prepay != null) await saveRepeatPrepay(prepay(id));
        }
        return id;
      });

  Future<void> deleteLoan(int id) =>
      (db.delete(db.loans)..where((t) => t.id.equals(id))).go();

  Future<void> addEvent(LoanEventsCompanion c) => db.into(db.loanEvents).insert(c);
  Future<void> deleteEvent(int id) =>
      (db.delete(db.loanEvents)..where((t) => t.id.equals(id))).go();

  Future<void> saveRepeatPrepay(RepeatPrepaysCompanion c) => c.id.present
      ? (db.update(db.repeatPrepays)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.repeatPrepays).insert(c);
  Future<void> deleteRepeatPrepay(int id) =>
      (db.delete(db.repeatPrepays)..where((t) => t.id.equals(id))).go();

  /// Moves a repeating prepayment on to [next], adding it to the loan first
  /// when [amount] was paid. Does nothing if this one was already settled.
  Future<bool> settleRepeatPrepay(RepeatPrepay p, DateTime next, {int? amount, DateTime? date}) =>
      db.transaction(() async {
        final moved = await (db.update(db.repeatPrepays)
              ..where((t) => t.id.equals(p.id) & t.nextDate.equalsValue(p.nextDate)))
            .write(RepeatPrepaysCompanion(nextDate: Value(next)));
        if (moved == 0) return false;
        if (amount != null) {
          await addEvent(LoanEventsCompanion.insert(
              loanId: p.loanId,
              type: LoanEventType.prepayment,
              date: date ?? p.nextDate,
              effect: p.effect,
              amount: Value(amount),
              planId: Value(p.id)));
        }
        return true;
      });

  Future<void> setPayment(int loanId, int number, {DateTime? paidOn, int? amount}) =>
      db.into(db.loanPayments).insertOnConflictUpdate(LoanPaymentsCompanion.insert(
          loanId: loanId, number: number, paidOn: Value(paidOn), amount: Value(amount)));

  /// For the reminder button: does nothing if the EMI is already marked, or if
  /// the loan changed and [due] is no longer that EMI's date.
  Future<void> markPaidIfOpen(int loanId, int number, DateTime due, DateTime now) async {
    final l = await (db.select(db.loans)..where((t) => t.id.equals(loanId))).getSingleOrNull();
    if (l == null || addMonths(l.firstEmi, number - 1, anchorDay: l.firstEmi.day) != due) return;
    await db.into(db.loanPayments).insert(
        LoanPaymentsCompanion.insert(
            loanId: loanId, number: number, paidOn: Value(now.isBefore(due) ? now : null)),
        mode: InsertMode.insertOrIgnore);
  }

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
        final row = await (db.select(db.settings)..where((t) => t.key.equals(splitKey)))
            .getSingleOrNull();
        final rules = SplitRule.decode(row?.value);
        if (rules.any((r) => r.categories.contains(id))) {
          final taken = rules.any((r) => r.categories.contains(moveTo));
          await saveSplitRules([for (final r in rules) r.moveCategory(id, taken ? null : moveTo)]);
        }
        await (db.delete(db.categories)
              ..where((t) => t.id.equals(id) & t.locked.equals(false)))
            .go();
      });

  Future<void> saveCard(CardsCompanion c) => c.id.present
      ? (db.update(db.cards)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.cards).insert(c);
  Future<void> deleteCard(int id) =>
      (db.delete(db.cards)..where((t) => t.id.equals(id))).go();
  Future<void> addCardPayment(int cardId, int amount, DateTime date) => db
      .into(db.cardPayments)
      .insert(CardPaymentsCompanion.insert(cardId: cardId, amount: amount, date: date));
  Future<void> deleteCardPayment(int id) =>
      (db.delete(db.cardPayments)..where((t) => t.id.equals(id))).go();

  Future<void> saveIou(IousCompanion c) => c.id.present
      ? (db.update(db.ious)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.ious).insert(c);
  Future<void> deleteIou(int id) => (db.delete(db.ious)..where((t) => t.id.equals(id))).go();
  Future<void> addIouPayment(int iouId, int amount, DateTime date) => db
      .into(db.iouPayments)
      .insert(IouPaymentsCompanion.insert(iouId: iouId, amount: amount, date: date));
  Future<void> deleteIouPayment(int id) =>
      (db.delete(db.iouPayments)..where((t) => t.id.equals(id))).go();

  /// Ties entries that name no property yet to [assetId].
  Future<void> linkRent(int categoryId, int assetId) => db.transaction(() async {
        await (db.update(db.entries)
              ..where((t) => t.categoryId.equals(categoryId) & t.assetId.isNull()))
            .write(EntriesCompanion(assetId: Value(assetId)));
        await (db.update(db.recurrings)
              ..where((t) => t.categoryId.equals(categoryId) & t.assetId.isNull()))
            .write(RecurringsCompanion(assetId: Value(assetId)));
      });

  Future<int> addRecurring(RecurringsCompanion c) => db.into(db.recurrings).insert(c);

  /// Saves an entry together with the repeating entry it starts.
  Future<void> saveRepeating(EntriesCompanion e, RecurringsCompanion r) =>
      db.transaction(() async {
        await saveEntry(e.copyWith(recurringId: Value(await addRecurring(r))));
      });
  Future<void> editRecurring(int id, RecurringsCompanion c) =>
      (db.update(db.recurrings)..where((t) => t.id.equals(id))).write(c);
  Future<void> deleteRecurring(int id) =>
      (db.delete(db.recurrings)..where((t) => t.id.equals(id))).go();

  /// Moves a repeating entry on, recording it first unless it was skipped.
  /// [keepAmount] makes a changed amount the usual one from now on.
  Future<void> settleRecurring(Recurring r, DateTime next,
          {required bool record, int? amount, DateTime? date, bool keepAmount = false}) =>
      db.transaction(() async {
        if (record) {
          await db.into(db.entries).insert(EntriesCompanion.insert(
              kind: r.kind,
              amount: amount ?? r.amount,
              categoryId: r.categoryId,
              date: date ?? r.nextDate,
              note: r.note,
              mode: Value(r.mode),
              cardId: Value(r.cardId),
              assetId: Value(r.assetId),
              recurringId: Value(r.id)));
        }
        await (db.update(db.recurrings)..where((t) => t.id.equals(r.id)))
            .write(RecurringsCompanion(
                nextDate: Value(next),
                amount: keepAmount && amount != null ? Value(amount) : const Value.absent()));
      });

  Future<void> saveExpected(ExpectedIncomesCompanion c) => c.id.present
      ? (db.update(db.expectedIncomes)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.expectedIncomes).insert(c);
  Future<int> deleteExpected(int id) =>
      (db.delete(db.expectedIncomes)..where((t) => t.id.equals(id))).go();

  /// Turns expected income into a real entry, once.
  Future<void> receiveExpected(ExpectedIncome e, int amount, DateTime date) =>
      db.transaction(() async {
        if (await deleteExpected(e.id) == 0) return;
        await saveEntry(EntriesCompanion.insert(
            kind: EntryKind.income,
            amount: amount,
            categoryId: e.categoryId,
            date: date,
            note: e.note));
      });

  Future<int> startChat(String title, int at) =>
      db.into(db.chatThreads).insert(ChatThreadsCompanion.insert(title: title, at: at));
  Future<void> deleteChats(Iterable<int> ids) =>
      (db.delete(db.chatThreads)..where((t) => t.id.isIn(ids))).go();
  Future<int> addChatLine(int threadId, String body, int at,
          {bool mine = false, String extra = ''}) =>
      db.transaction(() async {
        await (db.update(db.chatThreads)..where((t) => t.id.equals(threadId)))
            .write(ChatThreadsCompanion(at: Value(at)));
        return db.into(db.chatLines).insert(ChatLinesCompanion.insert(
            threadId: threadId, mine: mine, body: body, extra: Value(extra)));
      });

  /// Rewrites the cards of a chat line. [write] runs in the same transaction,
  /// so a card can never be added without also being marked as added.
  Future<void> setChatExtra(int lineId, String extra, [Future<void> Function()? write]) =>
      db.transaction(() async {
        await write?.call();
        await (db.update(db.chatLines)..where((t) => t.id.equals(lineId)))
            .write(ChatLinesCompanion(extra: Value(extra)));
      });

  Future<void> saveAsset(AssetsCompanion c) => c.id.present
      ? (db.update(db.assets)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.assets).insert(c);
  Future<void> deleteAsset(int id) =>
      (db.delete(db.assets)..where((t) => t.id.equals(id))).go();

  Future<void> setSetting(String key, String value) => db
      .into(db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  static const splitKey = 'splitRules';
  Future<void> saveSplitRules(List<SplitRule> rules) =>
      setSetting(splitKey, SplitRule.encode(rules));

  Future<void> setShare(int ruleId, double percent) async {
    final row = await (db.select(db.settings)..where((t) => t.key.equals(splitKey)))
        .getSingleOrNull();
    await saveSplitRules([
      for (final r in SplitRule.decode(row?.value))
        r.id == ruleId ? r.copyWith(percent: percent) : r
    ]);
  }

  /// Parents before children, so a restore satisfies the foreign keys.
  List<TableInfo> get _tables => [
        db.categories,
        db.loans,
        db.repeatPrepays,
        db.loanEvents,
        db.loanPayments,
        db.assets,
        db.cards,
        db.cardPayments,
        db.ious,
        db.iouPayments,
        db.recurrings,
        db.entries,
        db.expectedIncomes,
        db.chatThreads,
        db.chatLines,
        db.settings,
      ];

  Future<Map<String, dynamic>> dump() async => {
        for (final t in _tables)
          t.actualTableName: [
            for (final r in await db.customSelect('SELECT * FROM ${t.actualTableName}').get())
              r.data
          ],
      };

  /// Makes every open screen read the database again.
  void refresh() => db.markTablesUpdated(_tables);

  /// Replaces everything in one transaction: a bad file changes nothing.
  /// Tables and columns an older [schema] did not have keep their defaults.
  Future<void> restore(Map<String, dynamic> data, {required int schema}) async {
    await db.transaction(() async {
      await db.customStatement('PRAGMA defer_foreign_keys = ON');
      for (final t in _tables.reversed) {
        await db.customStatement('DELETE FROM ${t.actualTableName}');
      }
      for (final t in _tables) {
        final rows = data[t.actualTableName] as List?;
        if (rows == null && schema == db.schemaVersion) throw const FormatException();
        for (final row in rows ?? const []) {
          final cols = [
            for (final c in t.$columns)
              if (schema == db.schemaVersion || (row as Map).containsKey(c.name)) c.name
          ];
          await db.customInsert(
            'INSERT INTO ${t.actualTableName} (${cols.join(',')}) '
            'VALUES (${List.filled(cols.length, '?').join(',')})',
            variables: [for (final c in cols) Variable((row as Map)[c])],
          );
        }
      }
      if (schema < 2) await db.remindOldBills();
      if (schema < 3) await db.linkOldBills();
      if (schema < 4) await db.addOneTimeIncome();
    });
    refresh();
  }
}
