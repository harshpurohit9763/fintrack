import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import 'finance_store.dart';

/// Preferences as stored, for the app and for the pop-up form.
extension Prefs on FinanceStore {
  bool _flag(String k, bool d) => settings.containsKey(k) ? settings[k] == '1' : d;

  ThemeMode get themeMode =>
      ThemeMode.values.firstWhereOrNull((m) => m.name == settings['theme']) ?? ThemeMode.system;
  bool get lockOn => _flag('lock', false);
  bool get privateScreen => _flag('privateScreen', kReleaseMode);
  int get reminderHour =>
      int.tryParse(settings['reminderHour'] ?? '') ?? AppConstants.defaultReminderHour;
  bool get homeLetOut => _flag('homeLetOut', false);
  bool get widgetOn => _flag('widget', false);
}
