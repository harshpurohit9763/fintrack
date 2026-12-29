import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/dates.dart';
import '../core/utils/format.dart';
import 'finance_store.dart';

/// Preferences as stored, for the app and for the pop-up form.
extension Prefs on FinanceStore {
  bool _flag(String k, bool d) => settings.containsKey(k) ? settings[k] == '1' : d;

  ThemeMode get themeMode =>
      ThemeMode.values.firstWhereOrNull((m) => m.name == settings['theme']) ?? ThemeMode.system;
  /// Nothing here yet and the welcome screens were never finished.
  bool get needsWelcome =>
      !_flag('welcomed', false) && loans.isEmpty && entries.isEmpty && assets.isEmpty;
  bool get lockOn => _flag('lock', false);
  bool get privateScreen => _flag('privateScreen', kReleaseMode);
  int get reminderHour =>
      int.tryParse(settings['reminderHour'] ?? '') ?? AppConstants.defaultReminderHour;
  bool get homeLetOut => _flag('homeLetOut', false);
  /// Months between backup reminders. Zero is off.
  int get backupEvery => int.tryParse(settings['backupEvery'] ?? '') ?? AppConstants.backupEvery;
  DateTime? _date(String k) => DateTime.tryParse('${settings[k]}T00:00:00Z');
  DateTime? get lastBackup => _date('lastBackup');

  /// When the next backup should be made. Null when reminders are off or
  /// there is nothing to lose yet.
  DateTime? get backupDue {
    final from = lastBackup ?? _date('since');
    return backupEvery == 0 || from == null || (entries.isEmpty && loans.isEmpty)
        ? null
        : addMonths(from, backupEvery);
  }

  /// AI answers given today.
  int get answersToday {
    final kept = (settings['aiAnswers'] ?? '').split(' ');
    return kept.length == 2 && kept.first == Fmt.iso(now) ? int.tryParse(kept.last) ?? 0 : 0;
  }

  bool get widgetOn => _flag('widget', false);
}
