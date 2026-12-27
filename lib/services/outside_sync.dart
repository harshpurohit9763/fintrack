import 'dart:ui';

import 'package:fintrack_widget/fintrack_widget.dart';
import 'package:flutter/foundation.dart';

import '../controllers/finance_store.dart';
import '../controllers/prefs.dart';
import '../core/constants/app_constants.dart';
import '../data/repository.dart';
import 'widget_summary.dart';

/// After a write made without the app's own store, by a reminder button or the
/// pop-up form: redraws the widget and tells the app, if it is running.
/// The entry is already saved, so a failure here is only logged.
Future<void> syncOutside(Repository repo, {Future<void> Function(FinanceStore)? also}) async {
  IsolateNameServer.lookupPortByName(AppConstants.refreshPort)?.send(null);
  // A new store, so it has certainly read what was just written.
  final store = FinanceStore(repo)..onInit();
  try {
    if (!store.ready.value) await store.ready.stream.first;
    await syncWidget(store);
    await also?.call(store);
  } catch (e) {
    debugPrint('Sync after an outside entry failed: $e');
  } finally {
    store.onClose();
  }
}

Future<void> syncWidget(FinanceStore store) => updateHomeWidget(
    store.widgetOn ? widgetSummary(store, store.themeMode.name) : null);
