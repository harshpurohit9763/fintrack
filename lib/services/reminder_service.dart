import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../controllers/finance_store.dart';
import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';
import '../domain/enums.dart';

class Reminder {
  const Reminder(this.at, this.title, this.body, this.loanId);
  final DateTime at;
  final String title;
  final String body;
  final int loanId;
}

/// Works out reminders from the schedule. Pure, so it can be tested.
List<Reminder> planReminders(List<LoanView> loans, DateTime now, int hour) {
  final out = <Reminder>[];
  for (final l in loans) {
    final open = l.schedule.rows
        .where((r) => r.status == EmiStatus.pending || r.status == EmiStatus.upcoming)
        .take(AppConstants.reminderInstalmentsAhead);
    for (final r in open) {
      for (final d in l.reminderDays) {
        final at = DateTime(r.due.year, r.due.month, r.due.day - d, hour);
        if (!at.isAfter(now)) continue;
        out.add(Reminder(
          at,
          AppStrings.reminderTitle(l.loan.name, d),
          AppStrings.reminderBody(Fmt.money(r.emi), Fmt.dayShort(r.due)),
          l.loan.id,
        ));
      }
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(AppConstants.maxScheduledReminders).toList();
}

class ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  void Function(int loanId)? onOpen;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'emi_reminders',
      AppStrings.reminderChannel,
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.private,
    ),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification')),
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
    );
  }

  Future<void> openLaunchReminder() async {
    final d = await _plugin.getNotificationAppLaunchDetails();
    if (d?.didNotificationLaunchApp ?? false) _open(d!.notificationResponse?.payload);
  }

  void _open(String? payload) {
    final id = int.tryParse(payload ?? '');
    if (id != null) onOpen?.call(id);
  }

  Future<bool> allowed() async => await _android?.areNotificationsEnabled() ?? false;
  Future<bool> request() async => await _android?.requestNotificationsPermission() ?? false;

  Future<void> sync(List<LoanView> loans, int hour) async {
    try {
      await _plugin.cancelAllPendingNotifications();
      final plan = planReminders(loans, DateTime.now(), hour);
      for (var i = 0; i < plan.length; i++) {
        await _plugin.zonedSchedule(
          id: i + 1,
          title: plan[i].title,
          body: plan[i].body,
          scheduledDate: tz.TZDateTime.from(plan[i].at, tz.UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: '${plan[i].loanId}',
        );
      }
    } catch (e) {
      debugPrint('Reminder sync failed: $e');
    }
  }

  Future<void> test() => _plugin.show(
        id: 0,
        title: AppStrings.reminderTestTitle,
        body: AppStrings.reminderTestBody,
        notificationDetails: _details,
      );
}
