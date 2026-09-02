import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:permission_handler/permission_handler.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static void _configureLocalTimeZone() {
    tzdata.initializeTimeZones();

    // 1. Try resolving location by device timezone name
    try {
      final String timeZoneName = DateTime.now().timeZoneName;
      if (tz.timeZoneDatabase.locations.containsKey(timeZoneName)) {
        tz.setLocalLocation(tz.getLocation(timeZoneName));
        return;
      }
    } catch (_) {}

    // 2. Try matching location by current UTC offset
    try {
      final offset = DateTime.now().timeZoneOffset;
      for (final entry in tz.timeZoneDatabase.locations.entries) {
        if (Duration(milliseconds: entry.value.currentTimeZone.offset) == offset) {
          tz.setLocalLocation(entry.value);
          return;
        }
      }
    } catch (_) {}

    // 3. Fallback to Asia/Jakarta or existing local
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      tz.setLocalLocation(tz.local);
    }
  }

  static Future<void> initialize() async {
    _configureLocalTimeZone();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);

    // Explicitly create notification channel for Android 8.0+
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          'daily_reminder',
          'Daily Reminder',
          description: 'Pengingat harian untuk mencatat pengeluaran',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
  }

  // Request all notification-related permissions (must be called after UI is rendered)
  static Future<bool> requestPermission() async {
    // 1. Request POST_NOTIFICATIONS permission (Android 13+)
    final notifResult = await _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    debugPrint('[NotificationHelper] POST_NOTIFICATIONS granted: $notifResult');

    // If notifications are explicitly denied, reminders cannot be displayed
    if (notifResult == false) {
      return false;
    }

    // 2. Check SCHEDULE_EXACT_ALARM permission (Android 13+/14+)
    try {
      final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
      debugPrint('[NotificationHelper] SCHEDULE_EXACT_ALARM status: $exactAlarmStatus');
      if (!exactAlarmStatus.isGranted) {
        final result = await Permission.scheduleExactAlarm.request();
        debugPrint('[NotificationHelper] SCHEDULE_EXACT_ALARM request result: $result');
      }
    } catch (e) {
      debugPrint('[NotificationHelper] Exact alarm check notice: $e');
    }

    // 3. Request battery optimization ignore to ensure alarms fire when app is killed
    try {
      if (await Permission.ignoreBatteryOptimizations.isDenied) {
        await Permission.ignoreBatteryOptimizations.request();
      }
    } catch (e) {
      debugPrint('[NotificationHelper] Battery optimization notice: $e');
    }

    return true;
  }

  /// Check if exact alarm permission is granted without requesting
  static Future<bool> hasExactAlarmPermission() async {
    try {
      final status = await Permission.scheduleExactAlarm.status;
      return status.isGranted;
    } catch (_) {
      return false;
    }
  }

  static Future<String> scheduleDailyReminder(TimeOfDay time, String title, String body) async {
    await cancelReminder();

    final hasPermission = await hasExactAlarmPermission();
    bool useExact = hasPermission;

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    // If the scheduled time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    final androidDetails = const AndroidNotificationDetails(
      'daily_reminder',
      'Daily Reminder',
      channelDescription: 'Pengingat harian untuk mencatat pengeluaran',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    final notificationDetails = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        0,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: useExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      final type = useExact ? 'Exact' : 'Inexact';
      debugPrint('[NotificationHelper] Daily reminder scheduled ($type) at ${time.hour}:${time.minute.toString().padLeft(2, '0')} for $scheduledDate');
      return 'Success ($type)';
    } catch (e) {
      debugPrint('[NotificationHelper] Error scheduling reminder with exact: $e, attempting inexact fallback...');
      // Fallback to inexact if exact scheduling threw an error
      try {
        await _plugin.zonedSchedule(
          0,
          title,
          body,
          scheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        debugPrint('[NotificationHelper] Daily reminder fallback to Inexact scheduled successfully');
        return 'Success (Inexact)';
      } catch (e2) {
        debugPrint('[NotificationHelper] Error scheduling fallback reminder: $e2');
        return 'Failed: $e2';
      }
    }
  }

  static Future<void> cancelReminder() async {
    await _plugin.cancel(0);
  }
}
