import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/utils/dates.dart';
import '../domain/enums.dart';
import '../domain/income_split.dart';
import 'database.dart';

/// What a line of a bank statement turns into.
sealed class RowAction {
  const RowAction();
}

class LeaveRow extends RowAction {
  const LeaveRow();
}

class AddRow extends RowAction {
  const AddRow(this.entry);
  final EntriesCompanion entry;
}

class BillRow extends RowAction {
  const BillRow(this.bill, this.next, this.amount, this.date);
  final Recurring bill;
  final DateTime next, date;
  final int amount;
}

class ExpectedRow extends RowAction {
  const ExpectedRow(this.income, this.amount, this.date);
  final ExpectedIncome income;
  final int amount;
  final DateTime date;
}

class CardRow extends RowAction {
  const CardRow(this.cardId, this.amount, this.date);
  final int cardId, amount;
  final DateTime date;
}

class PrepayRow extends RowAction {
  const PrepayRow(this.plan, this.next, this.amount, this.date);
  final RepeatPrepay plan;
  final DateTime next, date;
  final int amount;
}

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

  Future<int> addEntry(EntriesCompanion c) => db.into(db.entries).insert(c);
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
  Future<int> addCardPayment(int cardId, int amount, DateTime date) => db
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
  Future<int?> settleRecurring(Recurring r, DateTime next,
          {required bool record, int? amount, DateTime? date, bool keepAmount = false}) =>
      db.transaction(() async {
        int? id;
        if (record) {
          id = await addEntry(EntriesCompanion.insert(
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
        return id;
      });

  Future<void> saveExpected(ExpectedIncomesCompanion c) => c.id.present
      ? (db.update(db.expectedIncomes)..where((t) => t.id.equals(c.id.value))).write(c)
      : db.into(db.expectedIncomes).insert(c);
  Future<int> deleteExpected(int id) =>
      (db.delete(db.expectedIncomes)..where((t) => t.id.equals(id))).go();

  /// Turns expected income into a real entry, once.
  Future<int?> receiveExpected(ExpectedIncome e, int amount, DateTime date) =>
      db.transaction(() async {
        if (await deleteExpected(e.id) == 0) return null;
        return addEntry(EntriesCompanion.insert(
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

  Stream<List<Goal>> goals() => db.select(db.goals).watch();
  Stream<List<GoalMove>> goalMoves() => (db.select(db.goalMoves)
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.id)]))
      .watch();

  /// [opening] is what a new goal already holds.
  Future<void> saveGoal(GoalsCompanion c, {int opening = 0, DateTime? on}) =>
      db.transaction(() async {
        if (c.id.present) {
          await (db.update(db.goals)..where((t) => t.id.equals(c.id.value))).write(c);
          return;
        }
        final id = await db.into(db.goals).insert(c);
        if (opening > 0) {
          await db.into(db.goalMoves).insert(GoalMovesCompanion.insert(
              goalId: id, amount: opening, date: on!, opening: const Value(true)));
        }
      });
  Future<void> deleteGoal(int id) => (db.delete(db.goals)..where((t) => t.id.equals(id))).go();
  Future<void> moveGoal(int goalId, int amount, DateTime date) => db
      .into(db.goalMoves)
      .insert(GoalMovesCompanion.insert(goalId: goalId, amount: amount, date: date));
  Future<void> deleteGoalMove(int id) =>
      (db.delete(db.goalMoves)..where((t) => t.id.equals(id))).go();

  Stream<List<Paper>> papers() =>
      (db.select(db.papers)..orderBy([(t) => OrderingTerm.desc(t.id)])).watch();

  /// Pages without their bytes, which are read only when shown.
  Stream<List<({int id, int paperId, bool pdf})>> paperPages() {
    final p = db.paperPages;
    return (db.selectOnly(p)
          ..addColumns([p.id, p.paperId, p.pdf])
          ..orderBy([OrderingTerm(expression: p.id)]))
        .map((r) => (id: r.read(p.id)!, paperId: r.read(p.paperId)!, pdf: r.read(p.pdf)!))
        .watch();
  }

  Future<Uint8List?> paperBytes(int pageId) async =>
      (await (db.select(db.paperPages)..where((t) => t.id.equals(pageId))).getSingleOrNull())
          ?.bytes;
  Future<int> paperBytesTotal() async =>
      (await db.customSelect('SELECT coalesce(sum(length(bytes)), 0) AS n FROM paper_pages')
              .getSingle())
          .read<int>('n');

  Future<void> savePaper(PapersCompanion c,
          {List<({bool pdf, Uint8List bytes})> add = const [], Set<int> remove = const {}}) =>
      db.transaction(() async {
        final int id;
        if (c.id.present) {
          id = c.id.value;
          await (db.update(db.papers)..where((t) => t.id.equals(id))).write(c);
        } else {
          id = await db.into(db.papers).insert(c);
        }
        await (db.delete(db.paperPages)..where((t) => t.id.isIn(remove))).go();
        for (final p in add) {
          await db.into(db.paperPages).insert(
              PaperPagesCompanion.insert(paperId: id, pdf: p.pdf, bytes: p.bytes));
        }
      });
  Future<void> deletePaper(int id) =>
      (db.delete(db.papers)..where((t) => t.id.equals(id))).go();

  Stream<List<Statement>> statements() =>
      (db.select(db.statements)..orderBy([(t) => OrderingTerm.desc(t.id)])).watch();
  Stream<List<StatementRow>> statementRows() => (db.select(db.statementRows)
        ..orderBy([(t) => OrderingTerm(expression: t.id)]))
      .watch();

  /// Saves what was decided about a statement, all of it or nothing.
  Future<void> saveStatement(
          String name, DateTime on, List<(StatementRowsCompanion, RowAction)> rows) =>
      db.transaction(() async {
        final id = await db
            .into(db.statements)
            .insert(StatementsCompanion.insert(name: name, importedOn: on));
        for (final (r, action) in rows) {
          final (entry, undo) = await _apply(action);
          // Left out before and changed now: the new decision stays.
          await (db.delete(db.statementRows)..where((t) => t.print.equals(r.print.value))).go();
          await db.into(db.statementRows).insert(r.copyWith(
              statementId: Value(id),
              entryId: Value(entry),
              undo: Value(undo == null ? '' : jsonEncode(undo))));
        }
      });

  Future<(int?, Map<String, Object?>?)> _apply(RowAction a) async {
    switch (a) {
      case LeaveRow():
        return (null, null);
      case AddRow(:final entry):
        return (await addEntry(entry), null);
      case BillRow(:final bill, :final next, :final amount, :final date):
        return (
          await settleRecurring(bill, next, record: true, amount: amount, date: date),
          {'bill': bill.id, 'next': bill.nextDate.toIso8601String()}
        );
      case ExpectedRow(:final income, :final amount, :final date):
        return (await receiveExpected(income, amount, date), {'expected': income.toJson()});
      case CardRow(:final cardId, :final amount, :final date):
        return (null, {'cardPayment': await addCardPayment(cardId, amount, date)});
      case PrepayRow(:final plan, :final next, :final amount, :final date):
        await settleRepeatPrepay(plan, next, amount: amount, date: date);
        return (
          null,
          {'plan': plan.id, 'paid': date.toIso8601String(), 'next': plan.nextDate.toIso8601String()}
        );
    }
  }

  /// Takes back everything a statement added.
  Future<void> undoStatement(int id) => db.transaction(() async {
        final rows =
            await (db.select(db.statementRows)..where((t) => t.statementId.equals(id))).get();
        for (final r in rows.reversed) {
          if (r.undo.isEmpty) continue;
          final u = jsonDecode(r.undo) as Map<String, dynamic>;
          DateTime day(String k) => DateTime.parse(u[k] as String).asDate;
          if (u['bill'] case final int bill when r.entryId != null) {
            await editRecurring(bill, RecurringsCompanion(nextDate: Value(day('next'))));
          }
          if (u['cardPayment'] case final int payment) await deleteCardPayment(payment);
          if (u['expected'] case final Map<String, dynamic> e when r.entryId != null) {
            await db.into(db.expectedIncomes).insert(ExpectedIncome.fromJson(e),
                mode: InsertMode.insertOrIgnore);
          }
          if (u['plan'] case final int plan) {
            final gone = await (db.delete(db.loanEvents)
                  ..where((t) =>
                      t.planId.equals(plan) &
                      t.date.equalsValue(day('paid')) &
                      t.amount.equals(-r.amount)))
                .go();
            if (gone > 0) {
              await (db.update(db.repeatPrepays)..where((t) => t.id.equals(plan)))
                  .write(RepeatPrepaysCompanion(nextDate: Value(day('next'))));
            }
          }
        }
        await (db.delete(db.entries)
              ..where((t) => t.id.isIn(rows.map((r) => r.entryId).nonNulls)))
            .go();
        await (db.delete(db.statements)..where((t) => t.id.equals(id))).go();
      });

  Stream<List<FamilyFile>> family() => (db.select(db.familyFiles)
        ..orderBy([(t) => OrderingTerm(expression: t.person)]))
      .watch();
  Future<void> saveFamily(FamilyFilesCompanion c) =>
      db.into(db.familyFiles).insertOnConflictUpdate(c);
  Future<void> deleteFamily(String source) =>
      (db.delete(db.familyFiles)..where((t) => t.source.equals(source))).go();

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
        db.goals,
        db.goalMoves,
        db.papers,
        db.paperPages,
        db.statements,
        db.statementRows,
        db.familyFiles,
        db.settings,
      ];

  Future<Map<String, dynamic>> dump() async => {
        for (final t in _tables)
          t.actualTableName: [
            for (final r in await db.customSelect('SELECT * FROM ${t.actualTableName}').get())
              {for (final e in r.data.entries) e.key: _packed(e.value)}
          ],
      };

  /// A backup is text, so photos travel as base64.
  static Object? _packed(Object? v) => v is Uint8List ? base64Encode(v) : v;
  static Object? _unpacked(GeneratedColumn c, Object? v) =>
      v is String && c.type == DriftSqlType.blob ? base64Decode(v) : v;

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
              if (schema == db.schemaVersion || (row as Map).containsKey(c.name)) c
          ];
          await db.customInsert(
            'INSERT INTO ${t.actualTableName} (${cols.map((c) => c.name).join(',')}) '
            'VALUES (${List.filled(cols.length, '?').join(',')})',
            variables: [for (final c in cols) Variable(_unpacked(c, (row as Map)[c.name]))],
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
