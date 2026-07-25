import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder.dart';

/// Wraps `flutter_local_notifications` + `timezone` to schedule exact,
/// high-priority local notifications that fire even if the app is
/// closed or the device has rebooted (see AndroidManifest receivers).
class NotificationService {
  NotificationService._internal();
  static final NotificationService instance = NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// The Android notification channel used for all reminders.
  /// A single, consistent channel keeps sound/vibration/importance
  /// behavior predictable (same idea used by Athkar-style reminder apps).
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'reminders_channel', // id
    'Reminders', // user-visible name
    description: 'Notifications for your saved reminders.',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  /// Called from main() before runApp(). Sets up timezones, the plugin,
  /// the Android notification channel, and requests runtime permissions.
  Future<void> init({
    required void Function(String? payload) onNotificationTap,
  }) async {
    // 1. Timezone database is required for accurate zonedSchedule() firing.
    tz_data.initializeTimeZones();
    try {
      final String localTz = DateTime.now().timeZoneName;
      tz.setLocalLocation(tz.getLocation(localTz));
    } catch (_) {
      // Fallback: if the device timezone name isn't recognized by the
      // `timezone` package database, default to UTC offset detection.
      tz.setLocalLocation(tz.local);
    }

    // 2. Initialize the plugin for Android (this app targets Android).
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Fired when the user taps the notification -> opens the app.
        onNotificationTap(response.payload);
      },
    );

    // 3. Create the Android notification channel explicitly so we can
    // control importance/sound/vibration ahead of the first notification.
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_channel);

    // 4. Request runtime permissions required on modern Android.
    await requestPermissions();
  }

  /// Requests POST_NOTIFICATIONS (Android 13+) and exact-alarm scheduling
  /// permission (Android 12+). Safe to call multiple times.
  Future<void> requestPermissions() async {
    if (!Platform.isAndroid) return;

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    // Android 13+ (API 33+) notification permission.
    await androidPlugin?.requestNotificationsPermission();

    // Android 12+ (API 31+) exact alarm permission — needed so the
    // reminder fires at the *exact* chosen minute rather than being
    // batched/delayed by the OS.
    await androidPlugin?.requestExactAlarmsPermission();
  }

  /// Schedules a single exact notification for [reminder].
  Future<void> scheduleNotification(Reminder reminder) async {
    final tz.TZDateTime scheduledDate =
        tz.TZDateTime.from(reminder.dateTime, tz.local);

    // Don't schedule notifications for times already in the past.
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) return;

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max, // high priority
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      vibrationPattern: null, // use the default device vibration pattern
      icon: '@mipmap/ic_launcher',
      styleInformation: BigTextStyleInformation(reminder.text),
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
    );

    await _plugin.zonedSchedule(
      reminder.notificationId,
      'Reminder', // fixed title, per spec
      reminder.text, // body = the user's reminder text
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: reminder.id,
    );
  }

  /// Cancels a previously scheduled notification (used on delete/edit).
  Future<void> cancelNotification(Reminder reminder) async {
    await _plugin.cancel(reminder.notificationId);
  }

  /// Re-schedules: cancel any existing notification for this reminder,
  /// then schedule the new one. Used when editing a reminder's time/text.
  Future<void> rescheduleNotification(Reminder reminder) async {
    await cancelNotification(reminder);
    await scheduleNotification(reminder);
  }
}
