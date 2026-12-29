import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:get/get.dart' hide Value;

import '../core/constants/app_strings.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../data/repository.dart';
import '../domain/enums.dart';
import '../domain/statement.dart';
import '../services/statement_matcher.dart';
import '../services/statement_reader.dart';
import 'finance_store.dart';
import 'settings_controller.dart';

/// Reads one statement, shows what it would do, and saves it once the user
/// agrees. Nothing is written before that.
class StatementController extends GetxController {
  StatementController(this.settings);
  final SettingsController settings;
  FinanceStore get store => settings.store;

  /// Null for a bank account.
  final cardId = RxnInt();
  final file = Rxn<StatementFile>();
  final items = <StatementItem>[].obs;
  final busy = false.obs;

  /// Set while the file waits for its password.
  Uint8List? _locked;
  final needsPassword = false.obs;
  final passwordError = RxnString();
  final password = TextEditingController();

  @override
  void onClose() {
    password.dispose();
    super.onClose();
  }

  Future<void> pick() async {
    if (busy.value) return;
    try {
      final bytes = await settings.outside(settings.platform.openFile);
      if (bytes != null) await _read(bytes);
    } catch (e) {
      debugPrint('File not opened: $e');
      AppOverlay.toast(AppStrings.statementProblem(StatementProblem.broken), tone: ToastTone.bad);
    }
  }

  Future<void> unlock() async {
    final b = _locked;
    if (b != null) await _read(b, password.text);
  }

  Future<void> _read(Uint8List bytes, [String? pass]) async {
    busy.value = true;
    try {
      final f = await StatementReader.read(bytes, password: pass, card: cardId.value != null);
      items.assignAll(StatementMatcher(store, cardId: cardId.value).match(f.lines));
      file.value = f;
      _locked = null;
      needsPassword.value = false;
      password.clear();
    } on StatementException catch (e) {
      final pdf = StatementReader.isPdf(bytes);
      if (pdf &&
          (e.problem == StatementProblem.password || e.problem == StatementProblem.wrongPassword)) {
        _locked = bytes;
        needsPassword.value = true;
        passwordError.value = e.problem == StatementProblem.wrongPassword
            ? AppStrings.statementProblem(e.problem)
            : null;
      } else {
        AppOverlay.toast(AppStrings.statementProblem(e.problem), tone: ToastTone.bad);
      }
    } finally {
      busy.value = false;
    }
  }

  void change(StatementItem i, RowPlan plan, {Category? category, int? card, String? name}) {
    i.plan = plan;
    if (name != null && name.trim().isNotEmpty) i.name = name.trim();
    if (category != null) i.category = category;
    if (card != null) i.cardId = card;
    i.reason = plan == RowPlan.card ? AppStrings.rowCard(store.card(i.cardId)?.card.name ?? '') : '';
    items.refresh();
  }

  void clear() {
    file.value = null;
    items.clear();
  }

  List<StatementItem> get writing => items.where((i) => i.writes).toList();

  RowAction _action(StatementItem i) {
    final d = i.line.date;
    return switch (i.plan) {
      RowPlan.add => AddRow(EntriesCompanion.insert(
          kind: i.into ? EntryKind.income : EntryKind.expense,
          amount: i.amount,
          categoryId: i.category!.id,
          date: d,
          note: i.name,
          cardId: Value(cardId.value),
          mode: Value(cardId.value != null ? PaymentMode.creditCard : _mode(i.line.text)))),
      RowPlan.bill => BillRow(i.bill!, _next(i.bill!), i.amount, d),
      RowPlan.expected => ExpectedRow(i.income!, i.amount, d),
      RowPlan.card => CardRow(i.cardId!, i.amount, d),
      RowPlan.prepay =>
        PrepayRow(
            i.prepay!, FinanceStore.prepayRule(i.prepay!).after(i.prepay!.nextDate), i.amount, d),
      RowPlan.counted || RowPlan.leave => const LeaveRow(),
    };
  }

  static DateTime _next(Recurring r) => FinanceStore.nextAfter(r, r.nextDate);

  static PaymentMode? _mode(String text) {
    final t = text.toLowerCase();
    if (t.contains('upi')) return PaymentMode.upi;
    if (RegExp(r'\bpos\b|debit card').hasMatch(t)) return PaymentMode.debitCard;
    return RegExp(r'\b(?:neft|imps|rtgs|ach|nach)\b').hasMatch(t) ? PaymentMode.netBanking : null;
  }

  Future<bool> save() async {
    if (busy.value || file.value == null) return false;
    busy.value = true;
    try {
      final lines = file.value!.lines, card = store.card(cardId.value);
      await store.repo.saveStatement(
          AppStrings.statementName(card?.card.name, lines.first.date, lines.last.date),
          store.now,
          [
            for (final i in items)
              // Known and unchanged lines keep what was decided about them.
              if (!i.seen || i.writes)
                (
                  StatementRowsCompanion.insert(
                      statementId: 0,
                      print: i.print,
                      date: i.line.date,
                      amount: i.line.amount,
                      narration: i.line.text,
                      state: switch (i.plan) {
                        RowPlan.counted => StatementRowState.counted,
                        RowPlan.leave => StatementRowState.left,
                        _ => StatementRowState.added,
                      }),
                  _action(i)
                )
          ]);
      AppOverlay.toast(AppStrings.statementSaved(writing.length));
      clear();
      return true;
    } catch (e) {
      debugPrint('Statement not saved: $e');
      AppOverlay.toast(AppStrings.statementNotSaved, tone: ToastTone.bad);
      return false;
    } finally {
      busy.value = false;
    }
  }

  Future<void> undo(Statement s) async {
    if (await AppOverlay.confirm(
        title: AppStrings.undoStatement,
        body: AppStrings.undoStatementBody,
        action: AppStrings.takeBack,
        danger: true)) {
      await store.repo.undoStatement(s.id);
    }
  }
}
