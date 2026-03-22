// API_SPEC.md Section 3 — NotificationService.
// DEC-008 — 3 channels: reminders, streak_alerts, daily_digest.
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:isar/isar.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../../models/task.dart';

/// Manages all local notifications for Seyal.
/// Must call init() before any other method.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Initialize flutter_local_notifications and create Android channels.
  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final localTimezoneInfo = await FlutterTimezone.getLocalTimezone();
      final localTimezone = localTimezoneInfo.identifier;
      if (tz.timeZoneDatabase.locations.containsKey(localTimezone)) {
        tz.setLocalLocation(tz.getLocation(localTimezone));
      } else {
        _setFallbackDeviceTimezone();
      }
    } catch (e) {
      _setFallbackDeviceTimezone();
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(initSettings);

    // Create 3 notification channels (DEC-008)
    const remindersChannel = AndroidNotificationChannel(
      'reminders',
      'Task Reminders',
      description: 'Notifications for scheduled task reminders',
      importance: Importance.high,
    );
    const streakAlertsChannel = AndroidNotificationChannel(
      'streak_alerts',
      'Streak Alerts',
      description: 'Notifications when a streak is at risk',
      importance: Importance.high,
    );
    const dailyDigestChannel = AndroidNotificationChannel(
      'daily_digest',
      'Daily Digest',
      description: 'Daily summary of task completion',
      importance: Importance.defaultImportance,
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(remindersChannel);
    await androidPlugin?.createNotificationChannel(streakAlertsChannel);
    await androidPlugin?.createNotificationChannel(dailyDigestChannel);

    _initialized = true;
  }

  void _setFallbackDeviceTimezone() {
    final offset = DateTime.now().timeZoneOffset.inMilliseconds;
    final fallbackLocation = tz.Location(
      'DeviceLocal',
      [0],
      [0],
      [tz.TimeZone(offset, isDst: false, abbreviation: 'LOCAL')],
    );
    tz.timeZoneDatabase.add(fallbackLocation);
    tz.setLocalLocation(fallbackLocation);
  }

  /// Returns true if POST_NOTIFICATIONS permission is granted.
  Future<bool> checkPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    final granted = await androidPlugin.areNotificationsEnabled();
    return granted ?? false;
  }

  /// Request POST_NOTIFICATIONS permission. Returns true if granted.
  Future<bool> requestPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    final granted = await androidPlugin.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Schedule a reminder notification for task.reminderTime on task.dueDate.
  Future<void> scheduleReminder(Task task) async {
    if (task.reminderTime == null) return;
    try {
      final reminder = task.reminderTime!;
      final dueDate = task.dueDate;

      var scheduledDate = tz.TZDateTime(
        tz.local,
        dueDate.year,
        dueDate.month,
        dueDate.day,
        reminder.hour,
        reminder.minute,
      );

      final now = tz.TZDateTime.now(tz.local);
      if (scheduledDate.isBefore(now)) {
        if (task.repeat == 0) {
          // If it's a non-repeating task and the time is already past, skip.
          return;
        } else {
          // If it's repeating, bump the start date so it schedules for its next occurrence
          scheduledDate = scheduledDate.add(const Duration(days: 1));
        }
      }

      const androidDetails = AndroidNotificationDetails(
        'reminders',
        'Task Reminders',
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);

      if (task.repeat == 0) {
        // once — single notification
        await _plugin.zonedSchedule(
          task.id,
          task.taskName,
          'Time to start your task.',
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } else {
        // Repeating — schedule as daily repeating (simplified)
        await _plugin.zonedSchedule(
          task.id,
          task.taskName,
          'Time to start your task.',
          scheduledDate,
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } on Exception catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-011][NotificationService.scheduleReminder] '
            'Notification scheduling failed for taskId ${task.id}: $e');
      }
      throw NotificationScheduleException('ERR-011', e.toString());
    }
  }

  /// Cancel the scheduled reminder for the given taskId.
  Future<void> cancelReminder(Id taskId) async {
    try {
      await _plugin.cancel(taskId);
    } on Exception catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][NotificationService.cancelReminder] '
            'Cancel failed for taskId $taskId: $e');
      }
    }
  }

  /// Schedule a daily 8:00 PM streak at-risk alert for a task.
  Future<void> scheduleStreakAtRiskAlert(Task task) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, 20, 0);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        'streak_alerts',
        'Streak Alerts',
        importance: Importance.high,
        priority: Priority.high,
      );
      const details = NotificationDetails(android: androidDetails);

      await _plugin.zonedSchedule(
        task.id + 10000,
        'Streak at risk! 🔥',
        '${task.taskName} — keep your ${task.currentStreak}-day streak alive.',
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } on Exception catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][NotificationService.scheduleStreakAtRiskAlert] '
            'Failed for taskId ${task.id}: $e');
      }
    }
  }

  /// Schedule a daily 9:00 PM digest notification.
  Future<void> scheduleDailyDigest({
    required int completedCount,
    required int remainingCount,
  }) async {
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate =
          tz.TZDateTime(tz.local, now.year, now.month, now.day, 21, 0);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        'daily_digest',
        'Daily Digest',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      const details = NotificationDetails(android: androidDetails);

      await _plugin.zonedSchedule(
        99999,
        'Seyal — Daily Digest',
        'You completed $completedCount tasks today. $remainingCount still pending.',
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } on Exception catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][NotificationService.scheduleDailyDigest] '
            'Failed: $e');
      }
    }
  }

  /// Cancel all scheduled notifications.
  Future<void> cancelAllNotifications() async {
    try {
      await _plugin.cancelAll();
    } on Exception catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][NotificationService.cancelAllNotifications] '
            'Failed: $e');
      }
    }
  }
}

class NotificationScheduleException implements Exception {
  final String errorCode;
  final String message;
  const NotificationScheduleException(this.errorCode, this.message);

  @override
  String toString() => 'NotificationScheduleException[$errorCode]: $message';
}
