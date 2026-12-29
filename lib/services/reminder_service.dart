import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../controllers/finance_store.dart';
import '../controllers/prefs.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/dates.dart';
import '../data/database.dart';
import '../data/open_database.dart';
import '../data/repository.dart';
import 'outside_sync.dart';
import 'reminder_plan.dart';

const _emiAction = 'paid';
const _icon = InitializationSettings(android: AndroidInitializationSettings('ic_notification'));

NotificationDetails get _emiDetails => NotificationDetails(
  android: AndroidNotificationDetails(
    'emi_reminders',
    AppStrings.reminderChannel,
    importance: Importance.high,
    priority: Priority.high,
    visibility: NotificationVisibility.private,
    actions: [AndroidNotificationAction(_emiAction, AppStrings.markPaid)],
  ),
);
NotificationDetails get _billDetails => NotificationDetails(
  android: AndroidNotificationDetails(
    'bill_reminders',
    AppStrings.billChannel,
    importance: Importance.high,
    priority: Priority.high,
    visibility: NotificationVisibility.private,
  ),
);

/// Runs on its own, with the app closed or open, when "Mark as paid" is tapped.
@pragma('vm:entry-point')
Future<void> onReminderButton(NotificationResponse r) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final plugin = FlutterLocalNotificationsPlugin();
  AppDatabase? db;
  try {
    final t = ReminderTarget.parse(r.payload);
    if (r.actionId != _emiAction || t?.number == null || t?.due == null) return;
    db = await openAppDatabase();
    await Repository(db).markPaidIfOpen(t!.id, t.number!, t.due!, today());
    for (final p in await plugin.pendingNotificationRequests()) {
      if (p.payload == r.payload) await plugin.cancel(id: p.id);
    }
    await syncOutside(Repository(db));
  } catch (e) {
    debugPrint('Reminder button failed: $e');
    await plugin.show(
        id: AppConstants.failureNotice,
        title: AppStrings.actionFailed,
        body: AppStrings.actionFailedBody,
        notificationDetails: _billDetails,
        payload: r.payload);
  } finally {
    await db?.close();
  }
}

class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  void Function(ReminderTarget)? onOpen;

  /// A reminder button wrote to the database behind the app's back.
  void Function()? onChanged;

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    final port = ReceivePort()..listen((_) => onChanged?.call());
    IsolateNameServer.removePortNameMapping(AppConstants.refreshPort);
    IsolateNameServer.registerPortWithName(port.sendPort, AppConstants.refreshPort);
    await _plugin.initialize(
      settings: _icon,
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
      onDidReceiveBackgroundNotificationResponse: onReminderButton,
    );
  }

  Future<void> openLaunchReminder() async {
    final d = await _plugin.getNotificationAppLaunchDetails();
    if (d?.didNotificationLaunchApp ?? false) _open(d!.notificationResponse?.payload);
  }

  void _open(String? payload) {
    final t = ReminderTarget.parse(payload);
    if (t != null) onOpen?.call(t);
  }

  Future<bool> allowed() async => await _android?.areNotificationsEnabled() ?? false;
  Future<bool> request() async => await _android?.requestNotificationsPermission() ?? false;

  Future<void> sync(FinanceStore store, int hour) async {
    try {
      final plan = planReminders(store, DateTime.now(), hour);
      await _plugin.cancelAllPendingNotifications();
      for (var i = 0; i < plan.length; i++) {
        final r = plan[i];
        await _plugin.zonedSchedule(
          id: i + 1,
          title: r.title,
          body: r.body,
          scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
          notificationDetails: r.target.kind == ReminderKind.emi ? _emiDetails : _billDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: r.target.text,
        );
      }
    } catch (e) {
      debugPrint('Reminder sync failed: $e');
    }
  }

  Future<void> syncAll(FinanceStore store) => sync(store, store.reminderHour);

  Future<void> test() => _plugin.show(
        id: 0,
        title: AppStrings.reminderTestTitle,
        body: AppStrings.reminderTestBody,
        notificationDetails: _billDetails,
      );
}
