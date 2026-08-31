import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:permission_handler/permission_handler.dart';

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tzdata.initializeTimeZones();
    // Default to a safe local timezone to avoid LocationNotFoundException
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(initSettings);
  }

  // Request all notification-related permissions (must be called after UI is rendered)
  static Future<bool> requestPermission() async {
    // 1. Request POST_NOTIFICATIONS permission (Android 13+)
    final notifResult = await _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
    debugPrint('[NotificationHelper] POST_NOTIFICATIONS granted: $notifResult');

    // 2. Request SCHEDULE_EXACT_ALARM permission (Android 13+/14+)
    //    This is REQUIRED for zonedSchedule to work with exactAllowWhileIdle
    final exactAlarmStatus = await Permission.scheduleExactAlarm.status;
    debugPrint('[NotificationHelper] SCHEDULE_EXACT_ALARM status: $exactAlarmStatus');
    if (!exactAlarmStatus.isGranted) {
      final result = await Permission.scheduleExactAlarm.request();
      debugPrint('[NotificationHelper] SCHEDULE_EXACT_ALARM request result: $result');
      if (!result.isGranted) {
        debugPrint('[NotificationHelper] WARNING: Exact alarm permission denied! Reminder will NOT fire.');
        return false;
      }
    }

    // 3. Request battery optimization ignore to ensure alarms fire when app is killed
    if (await Permission.ignoreBatteryOptimizations.isDenied) {
      await Permission.ignoreBatteryOptimizations.request();
    }

    return true;
  }

  /// Check if exact alarm permission is granted without requesting
  static Future<bool> hasExactAlarmPermission() async {
    final status = await Permission.scheduleExactAlarm.status;
    return status.isGranted;
  }

  static Future<String> scheduleDailyReminder(TimeOfDay time) async {
    await cancelReminder();

    // Verify exact alarm permission before scheduling
    final hasPermission = await hasExactAlarmPermission();
    bool useExact = true;
    
    if (!hasPermission) {
      debugPrint('[NotificationHelper] Cannot schedule reminder: SCHEDULE_EXACT_ALARM not granted');
      // Try requesting permission
      final granted = await requestPermission();
      if (!granted) {
        debugPrint('[NotificationHelper] Permission request failed, falling back to inexact alarm');
        useExact = false;
      }
    }

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, time.hour, time.minute);
    
    // Add a 1-minute buffer: if we are within 1 minute past the time, schedule for today so it fires immediately
    if (scheduledDate.isBefore(now.subtract(const Duration(minutes: 1)))) {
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
        'Monefy',
        'Sudahkah Anda mencatat pengeluaran hari ini?',
        scheduledDate,
        notificationDetails,
        androidScheduleMode: useExact 
            ? AndroidScheduleMode.exactAllowWhileIdle 
            : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      
      final type = useExact ? 'Exact' : 'Inexact (bisa telat)';
      debugPrint('[NotificationHelper] Daily reminder scheduled ($type) at ${time.hour}:${time.minute.toString().padLeft(2, '0')} for $scheduledDate');
      return 'Berhasil dijadwalkan ($type)';
    } catch (e) {
      debugPrint('[NotificationHelper] Error scheduling reminder: $e');
      return 'Gagal: $e';
    }
  }

  static Future<void> cancelReminder() async {
    await _plugin.cancel(0);
  }

  // Method untuk testing notifikasi secara langsung
  static Future<void> testNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'daily_reminder',
      'Daily Reminder',
      channelDescription: 'Pengingat harian untuk mencatat pengeluaran',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const notificationDetails = NotificationDetails(android: androidDetails);

    await _plugin.show(
      1, // ID berbeda dari reminder harian
      'Test Notifikasi Monefy',
      'Jika Anda melihat ini, sistem notifikasi berfungsi! 🎉',
      notificationDetails,
    );
  }
}

