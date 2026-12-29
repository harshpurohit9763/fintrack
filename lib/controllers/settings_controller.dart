import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/lang.dart';
import '../core/theme/app_dimens.dart';
import '../core/utils/format.dart';
import '../core/widgets/overlays.dart';
import '../data/database.dart';
import '../domain/enums.dart';
import '../services/backup_service.dart';
import '../services/family_share.dart';
import '../services/lock_service.dart';
import '../services/outside_sync.dart';
import '../services/platform_service.dart';
import '../services/reminder_service.dart';
import '../services/report_service.dart';
import 'finance_store.dart';
import 'prefs.dart';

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
  Worker? _worker, _wording;

  ThemeMode get themeMode => store.themeMode;
  bool get lockOn => store.lockOn;
  bool get privateScreen => store.privateScreen;
  bool get widgetOn => store.widgetOn;
  int get reminderHour => store.reminderHour;

  Future<void> _set(String k, String v) => store.repo.setSetting(k, v);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _worker = debounce(store.version, (_) => _sync(), time: const Duration(milliseconds: 400));
    // Every page is drawn again, as words are not observed one by one.
    _wording = ever(store.words, (_) => Get.updateLocale(Lang.locale));
    store.ready.value ? _start() : once(store.ready, (_) => _start());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _worker?.dispose();
    _wording?.dispose();
    super.onClose();
  }

  Future<void> _start() async {
    if (_started) return;
    _started = true;
    locked.value = lockOn;
    await platform.setPrivateScreen(privateScreen);
    remindersAllowed.value = await reminders.allowed();
    if (locked.value) unlock();
    if (!store.settings.containsKey('since')) await _set('since', Fmt.iso(store.now));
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
    await syncWidget(store);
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

  /// Returns once the home screen has taken over.
  Future<void> finishWelcome() async {
    await _set('welcomed', '1');
    while (store.needsWelcome) {
      await store.version.stream.first;
    }
  }

  /// A code of [Lang.all], or [Lang.phone].
  String get language => store.settings['language'] ?? Lang.phone;
  Future<void> setLanguage(String code) => _set('language', code);
  Future<void> setCurrency(String code) => _set('currency', code);

  Future<void> setTheme(ThemeMode m) => _set('theme', m.name);
  Future<void> setReminderHour(int h) => _set('reminderHour', '$h');
  Future<void> setBackupEvery(int months) => _set('backupEvery', '$months');
  Future<void> setSavingTarget(int? p) => _set('savingTarget', '${p ?? ''}');
  Future<void> setHomeLetOut(bool on) => _set('homeLetOut', on ? '1' : '0');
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
        if (await _save('fintrack-${Fmt.iso(store.now)}.ftb', 'application/octet-stream', bytes)) {
          await _set('lastBackup', Fmt.iso(store.now));
        }
      }, AppStrings.backupFailed);

  Future<Uint8List?> pickBackup() => outside(platform.openFile);

  Future<bool> restoreBackup(Uint8List file, String passphrase) async {
    var ok = false;
    await _job(() async {
      await backup.import(file, passphrase);
      await _set('lastBackup', Fmt.iso(store.now));
      ok = true;
      AppOverlay.toast(AppStrings.restored);
    }, AppStrings.restoreFailed);
    return ok;
  }

  Future<void> exportCsv() => _job(() async {
        await _save('fintrack-${Fmt.iso(store.now)}.csv', 'text/csv', ReportService.csv(store));
      }, AppStrings.exportFailed);

  Future<void> exportExcel() => _job(() async {
        await _save(
            'fintrack-${Fmt.iso(store.now)}.xlsx',
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ReportService.excel(store));
      }, AppStrings.exportFailed);

  /// Random and only for telling files of one person from another's.
  Future<String> _familyId() async {
    final had = store.settings['familyId'];
    if (had != null) return had;
    final r = Random.secure();
    final id = [for (var i = 0; i < 4; i++) r.nextInt(1 << 32).toRadixString(36)].join();
    await _set('familyId', id);
    return id;
  }

  Future<bool> shareFamily(String person, Set<FamilyPart> parts, String passphrase) async {
    var ok = false;
    await _job(() async {
      await _set('familyName', person);
      final bytes = await backup.sealText(
          FamilyShare.of(store, source: await _familyId(), person: person, parts: parts).encode(),
          passphrase);
      ok = await _save('fintrack-family-${Fmt.iso(store.now)}.ftf', 'application/octet-stream', bytes);
    }, AppStrings.familyFailed);
    return ok;
  }

  Future<bool> addFamily(Uint8List file, String passphrase) async {
    var ok = false;
    await _job(() async {
      final f = FamilyShare.decode(await backup.openText(file, passphrase));
      if (f.source == await _familyId()) {
        AppOverlay.toast(AppStrings.familyOwn, tone: ToastTone.bad);
        return;
      }
      final had = store.family.where((x) => x.source == f.source).firstOrNull;
      if (had != null && had.madeOn.isAfter(f.madeOn)) {
        AppOverlay.toast(AppStrings.familyOlder, tone: ToastTone.bad);
        return;
      }
      await store.repo.saveFamily(FamilyFilesCompanion.insert(
          source: f.source, person: f.person, madeOn: f.madeOn, data: f.encode()));
      ok = true;
      AppOverlay.toast(AppStrings.familyAdded(f.person));
    }, AppStrings.familyNotRead);
    return ok;
  }

  Future<void> exportYearPdf(YearSummary y) => _job(() async {
        await _save('fintrack-fy-${y.year}.pdf', 'application/pdf',
            await ReportService.yearPdf(y, letOut: store.homeLetOut));
      }, AppStrings.exportFailed);

  Future<void> exportLoanPdf(LoanView v) => _job(() async {
        await _save('loan-${v.loan.id}-${Fmt.iso(store.now)}.pdf', 'application/pdf',
            await ReportService.loanPdf(v, store.now));
      }, AppStrings.exportFailed);

  Future<void> savePage(String name, {required bool pdf, required Uint8List bytes}) =>
      _job(() => _save('$name.${pdf ? 'pdf' : 'jpg'}', pdf ? 'application/pdf' : 'image/jpeg', bytes),
          AppStrings.exportFailed);

  Future<bool> _save(String name, String mime, Uint8List bytes) async {
    final ok = await outside(() => platform.saveFile(name, mime, bytes));
    if (ok) AppOverlay.toast(AppStrings.fileSaved);
    return ok;
  }
}
