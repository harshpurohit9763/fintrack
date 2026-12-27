import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/finance_store.dart';
import '../controllers/money_controller.dart';
import '../controllers/prefs.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/controls.dart';
import '../core/widgets/display.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import 'entry_sheet.dart';
import 'recurring_sheet.dart';

enum QuickKind { expense, income, bill }

/// The form that opens over the home screen. True when something was saved.
///
/// With the app lock on, anyone holding the phone can add an entry, but sees
/// nothing already recorded until [unlock] succeeds.
Future<bool> openQuickSheet({required Future<bool> Function() unlock}) async {
  var saved = false;
  await AppOverlay.sheet<void>(
      title: AppStrings.quickAdd,
      dim: false,
      child: QuickSheet(unlock: unlock, onSaved: () => saved = true));
  return saved;
}

class QuickSheet extends StatefulWidget {
  const QuickSheet({super.key, required this.unlock, required this.onSaved});
  final Future<bool> Function() unlock;
  final VoidCallback onSaved;
  @override
  State<QuickSheet> createState() => _QuickSheetState();
}

class _QuickSheetState extends State<QuickSheet> {
  final _store = Get.find<FinanceStore>();
  var _kind = QuickKind.expense;
  late var _unlocked = !_store.lockOn;
  late final _form = EntryForm(_store, private: _store.lockOn);
  late final Worker _worker;
  var _open = <(int, DateTime)>{};

  List<Recurring> get _due =>
      _store.toConfirm.where((r) => r.kind == EntryKind.expense).toList();
  List<Recurring> get _bills => [..._due, ..._store.comingUp];
  Set<(int, DateTime)> get _dates => {for (final r in _bills) (r.id, r.nextDate)};

  @override
  void initState() {
    super.initState();
    _form.onInit();
    _open = _dates;
    _worker = ever(_store.version, (_) => _billsChanged());
  }

  @override
  void dispose() {
    _worker.dispose();
    _form.onClose();
    super.dispose();
  }

  /// One was settled. Stays open while others are still due.
  Future<void> _billsChanged() async {
    final before = _open;
    _open = _dates;
    if (_kind != QuickKind.bill || _open.containsAll(before)) return;
    widget.onSaved();
    if (_due.isNotEmpty) return;
    // The amount form closes itself first.
    await Future<void>.delayed(AppDimens.medium);
    if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _pick(QuickKind k) async {
    if (k == QuickKind.bill && !_unlocked) {
      if (!await widget.unlock() || !mounted) return;
      _unlocked = true;
    }
    if (k != QuickKind.bill) _form.setKind(EntryKind.values.byName(k.name));
    setState(() => _kind = k);
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppSegmented<QuickKind>(
            options: QuickKind.values,
            value: _kind,
            text: (k) => switch (k) {
                  QuickKind.expense => AppStrings.expense,
                  QuickKind.income => AppStrings.income,
                  QuickKind.bill => AppStrings.bill,
                },
            onChanged: _pick),
        const SizedBox(height: AppDimens.lg),
        if (_kind == QuickKind.bill)
          Obx(() {
            _store.version.value;
            final bills = _bills;
            return bills.isEmpty
                ? const EmptyState(
                    icon: Icons.receipt_long_rounded,
                    title: AppStrings.noneDue,
                    body: AppStrings.noneDueBody)
                : Column(children: [for (final r in bills) RecurringCard(r, key: ValueKey(r.id))]);
          })
        else
          EntryFields(_form, quick: true, onSaved: () {
            widget.onSaved();
            Navigator.pop(context);
          }),
      ]);
}
