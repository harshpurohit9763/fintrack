import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/theme/app_dimens.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../services/backup_service.dart';
import '../services/lock_service.dart';
import '../services/platform_service.dart';
import '../services/reminder_service.dart';
import '../services/report_service.dart';
import 'finance_store.dart';

/// Owns preferences, the app lock, and keeps reminders and the home-screen
/// widget in step with the store.
class SettingsController extends GetxController with WidgetsBindingObserver {
  SettingsController(this.store, this.platform, this.reminders, this.lock, this.backup);
  final FinanceStore store;
  final PlatformService platform;
  final ReminderService reminders;
  final LockService lock;
  final BackupService backup;

  final locked = false.obs;
  final busy = false.obs;
  final remindersAllowed = true.obs;
  DateTime? _leftAt;
  bool _external = false;
  bool _started = false;
  Worker? _worker;

  bool _flag(String k, bool d) => store.settings.containsKey(k) ? store.settings[k] == '1' : d;

  ThemeMode get themeMode =>
      ThemeMode.values.firstWhereOrNull((m) => m.name == store.settings['theme']) ??
      ThemeMode.system;
  bool get lockOn => _flag('lock', false);
  bool get privateScreen => _flag('privateScreen', kReleaseMode);
  bool get widgetOn => _flag('widget', false);
  int get reminderHour =>
      int.tryParse(store.settings['reminderHour'] ?? '') ?? AppConstants.defaultReminderHour;

  Future<void> _set(String k, String v) => store.repo.setSetting(k, v);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _worker = debounce(store.version, (_) => _sync(), time: const Duration(milliseconds: 400));
    store.ready.value ? _start() : once(store.ready, (_) => _start());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _worker?.dispose();
    super.onClose();
  }

  Future<void> _start() async {
    if (_started) return;
    _started = true;
    locked.value = lockOn;
    await platform.setPrivateScreen(privateScreen);
    remindersAllowed.value = await reminders.allowed();
    if (locked.value) unlock();
    platform.onLateResult = _lateResult;
    reminders.onChanged = store.repo.refresh;
    WidgetsBinding.instance.addPostFrameCallback((_) => _lateResult());
  }

  Future<void> _lateResult() async {
    switch (await platform.takeLateResult()) {
      case 'saved':
        AppOverlay.toast(AppStrings.fileSaved);
      case 'failed':
        AppOverlay.toast(AppStrings.fileNotSaved, tone: ToastTone.bad);
      case 'retry':
        AppOverlay.toast(AppStrings.pickAgain, tone: ToastTone.bad);
    }
  }

  Future<void> _sync() async {
    if (!store.ready.value) return;
    await reminders.sync(store, reminderHour);
    final due = store.dues.firstOrNull;
    final m = store.summary(store.now);
    await platform.updateWidget(!widgetOn
        ? null
        : {
            'dueLabel': due == null
                ? AppStrings.widgetNoDue
                : AppStrings.widgetDue(due.$1.loan.name, Fmt.dayShort(due.$2.due)),
            'dueAmount': due == null ? '' : Fmt.money(due.$2.emi),
            'spentLabel': AppStrings.widgetSpent,
            'spentAmount': Fmt.money(m.spend),
          });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) _leftAt = DateTime.now();
    if (state == AppLifecycleState.resumed) {
      final left = _leftAt;
      _leftAt = null;
      reminders.allowed().then((v) => remindersAllowed.value = v);
      // The day may have changed, or a reminder button may have been used.
      store.repo.refresh();
      if (_external) return;
      if (lockOn &&
          !locked.value &&
          left != null &&
          DateTime.now().difference(left) > AppConstants.relockAfter) {
        locked.value = true;
        unlock();
      }
    }
  }

  /// Runs something that leaves the app (a system file picker) without locking it.
  Future<T> outside<T>(Future<T> Function() run) async {
    _external = true;
    try {
      return await run();
    } finally {
      _external = false;
      _leftAt = null;
    }
  }

  Future<void> unlock() async {
    if (await lock.unlock()) locked.value = false;
  }

  /// Waits until the owner is in, so nothing opens on top of the lock.
  Future<void> whenUnlocked() async {
    if (!store.ready.value) await store.ready.stream.firstWhere((v) => v);
    await Future<void>.delayed(AppDimens.medium);
    if (locked.value) await locked.stream.firstWhere((v) => !v);
  }

  Future<void> setTheme(ThemeMode m) => _set('theme', m.name);
  Future<void> setReminderHour(int h) => _set('reminderHour', '$h');
  Future<void> setSavingTarget(int? p) => _set('savingTarget', '${p ?? ''}');
  Future<void> setWidget(bool on) => _set('widget', on ? '1' : '0');

  Future<void> setPrivateScreen(bool on) async {
    await _set('privateScreen', on ? '1' : '0');
    await platform.setPrivateScreen(on);
  }

  Future<void> setLock(bool on) async {
    if (!await lock.available()) {
      AppOverlay.toast(AppStrings.lockUnavailable, tone: ToastTone.bad);
      return;
    }
    // Either way the owner has to prove who they are.
    if (await lock.unlock()) await _set('lock', on ? '1' : '0');
  }

  Future<void> testReminder() async {
    if (!await allowReminders()) {
      AppOverlay.toast(AppStrings.remindersBlocked, tone: ToastTone.bad);
      return;
    }
    await reminders.test();
  }

  Future<bool> allowReminders() async =>
      remindersAllowed.value = await reminders.allowed() || await reminders.request();

  Future<void> _job(Future<void> Function() run, String failure) async {
    if (busy.value) return;
    busy.value = true;
    try {
      await run();
    } catch (e) {
      debugPrint('$e');
      AppOverlay.toast(failure, tone: ToastTone.bad);
    } finally {
      busy.value = false;
    }
  }

  Future<void> exportBackup(String passphrase) => _job(() async {
        final bytes = await backup.export(passphrase);
        await _save('fintrack-${Fmt.iso(store.now)}.ftb', 'application/octet-stream', bytes);
      }, AppStrings.backupFailed);

  Future<Uint8List?> pickBackup() => outside(platform.openFile);

  Future<bool> restoreBackup(Uint8List file, String passphrase) async {
    var ok = false;
    await _job(() async {
      await backup.import(file, passphrase);
      ok = true;
      AppOverlay.toast(AppStrings.restored);
    }, AppStrings.restoreFailed);
    return ok;
  }

  Future<void> exportCsv() => _job(() async {
        await _save('fintrack-${Fmt.iso(store.now)}.csv', 'text/csv', ReportService.csv(store));
      }, AppStrings.exportFailed);

  Future<void> exportYearPdf(YearSummary y) => _job(() async {
        await _save('fintrack-fy-${y.year}.pdf', 'application/pdf',
            await ReportService.yearPdf(y));
      }, AppStrings.exportFailed);

  Future<void> exportLoanPdf(LoanView v) => _job(() async {
        await _save('loan-${v.loan.id}-${Fmt.iso(store.now)}.pdf', 'application/pdf',
            await ReportService.loanPdf(v, store.now));
      }, AppStrings.exportFailed);

  Future<void> _save(String name, String mime, Uint8List bytes) async {
    if (await outside(() => platform.saveFile(name, mime, bytes))) {
      AppOverlay.toast(AppStrings.fileSaved);
    }
  }
}
