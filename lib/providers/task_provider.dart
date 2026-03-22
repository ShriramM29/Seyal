// Riverpod providers for task data.
// DEC-003 — Riverpod state management.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../models/label.dart';
import '../models/streak_log.dart';
import '../core/database/isar_service.dart';
import '../core/services/smart_sort_service.dart';
import '../core/services/streak_service.dart';
import '../core/notifications/notification_service.dart';
import 'settings_provider.dart';

/// Provider for the IsarService singleton.
final isarServiceProvider = Provider<IsarService>((_) => IsarService.instance);

/// Provider for the StreakService singleton.
final streakServiceProvider =
    Provider<StreakService>((_) => const StreakService());

/// Provider for the SmartSortService singleton.
final smartSortServiceProvider =
    Provider<SmartSortService>((_) => const SmartSortService());

/// Provider for the NotificationService singleton.
final notificationServiceProvider =
    Provider<NotificationService>((_) => NotificationService.instance);

// ─── Date State ───────────────────────────────────────────────────────────────

/// Selected date for the task list (defaults to today).
final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

// ─── Task List Provider ───────────────────────────────────────────────────────

/// Today's tasks. Invalidate after any mutation to refresh.
final taskListProvider = FutureProvider<List<Task>>((ref) async {
  final date = ref.watch(selectedDateProvider);
  final db = ref.watch(isarServiceProvider);
  final settings = ref.watch(settingsProvider);
  final smartSort = ref.watch(smartSortServiceProvider);

  await db.autoArchiveOldCompletedTasks();
  final tasks = await db.getTasksForDate(date);

  if (settings.smartSortEnabled) {
    return smartSort.sort(tasks);
  }
  return tasks;
});

// ─── Daily Stats Aggregator ─────────────────────────────────────────────────────

/// Single O(N) pass to calculate all stats for the day (progress, score, duration).
final _dailyStatsProvider =
    FutureProvider<({int completed, int total, int score, int estDuration})>(
        (ref) async {
  final tasks = await ref.watch(taskListProvider.future);
  final todayKey = _dateKey(DateTime.now());

  int completed = 0;
  int score = 0;
  int estDuration = 0;

  for (final t in tasks) {
    if (t.completedDates.contains(todayKey)) {
      completed++;
      if (t.priority == 2) {
        score += 3;
      } else if (t.priority == 1) {
        score += 2;
      } else {
        score += 1;
      }
    } else if (t.durationMinutes != null) {
      estDuration += t.durationMinutes!;
    }
  }

  return (
    completed: completed,
    total: tasks.length,
    score: score,
    estDuration: estDuration,
  );
});

// ─── Progress Providers ───────────────────────────────────────────────────────

/// Daily progress (0.0–1.0).
final dailyProgressProvider = FutureProvider<double>((ref) async {
  final stats = await ref.watch(_dailyStatsProvider.future);
  if (stats.total == 0) return 0.0;
  return stats.completed / stats.total;
});

/// Completed and total counts for today.
final dailyProgressCountProvider =
    FutureProvider<({int completed, int total})>((ref) async {
  final stats = await ref.watch(_dailyStatsProvider.future);
  return (completed: stats.completed, total: stats.total);
});

// ─── Daily Score Provider ─────────────────────────────────────────────────────

/// Sum of priority weights for completed tasks today (high=3, med=2, low=1).
final dailyScoreProvider = FutureProvider<int>((ref) async {
  final stats = await ref.watch(_dailyStatsProvider.future);
  return stats.score;
});

// ─── Duration Estimate Provider ───────────────────────────────────────────────

/// Estimated minutes remaining for incomplete tasks today.
final durationEstimateProvider = FutureProvider<int>((ref) async {
  final stats = await ref.watch(_dailyStatsProvider.future);
  return stats.estDuration;
});

// ─── Labels Provider ──────────────────────────────────────────────────────────

/// All labels sorted by usageCount descending.
final labelsProvider = FutureProvider<List<Label>>((ref) async {
  final db = ref.watch(isarServiceProvider);
  return db.getAllLabels();
});

// ─── Archived Tasks Provider ──────────────────────────────────────────────────

/// All archived tasks.
final archivedTasksProvider = FutureProvider<List<Task>>((ref) async {
  final db = ref.watch(isarServiceProvider);
  return db.getArchivedTasks();
});

// ─── Task Mutation Notifier ───────────────────────────────────────────────────

/// Handles all task mutations: complete, delete, save, reorder.
class TaskMutationNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Complete a task: writes completion date, recalculates streak,
  /// checks milestone, auto-archives once tasks.
  /// Complete a task for a given date (defaults to now).
  Future<Task> completeTask(Task task, [DateTime? targetDate]) async {
    final db = ref.read(isarServiceProvider);
    final streakSvc = ref.read(streakServiceProvider);

    final now = targetDate ?? DateTime.now();
    final effectiveDate = now.hour < kGracePeriodHour && targetDate == null
        ? DateTime(now.year, now.month, now.day - 1)
        : DateTime(now.year, now.month, now.day);
    final effectiveDateKey = _dateKey(effectiveDate);

    if (task.completedDates.contains(effectiveDateKey)) {
      return task; // Already completed today
    }

    final previousStreak = task.currentStreak;
    final updatedDates = List<String>.from(task.completedDates)
      ..add(effectiveDateKey);
    var updatedTask = task.copyWith(completedDates: updatedDates);

    // Recalculate streak
    updatedTask = streakSvc.recalculate(updatedTask);

    // Save task
    updatedTask = await db.saveTask(updatedTask);

    // Check and record milestone
    if (streakSvc.shouldTriggerMilestone(updatedTask, previousStreak)) {
      final log = StreakLog.create(
        taskId: updatedTask.id,
        milestoneDays: updatedTask.currentStreak,
      );
      try {
        await db.saveStreakLog(log);
      } on IsarWriteException catch (e) {
        if (kDebugMode) debugPrint('[SEYAL] StreakLog write failed: $e');
      }
    }

    // We NO LONGER auto-archive for once tasks immediately.
    // They stay until the next day, handled by autoArchiveOldCompletedTasks().

    _invalidateAll();
    return updatedTask;
  }

  /// Complete a task for a past date (Mark as Done Late).
  /// Adds the key with a '_late' suffix so it doesn't extend the streak.
  Future<Task> completeTaskLate(Task task, DateTime missedDate) async {
    final db = ref.read(isarServiceProvider);
    final missedDateKey =
        '${missedDate.year}-${missedDate.month.toString().padLeft(2, '0')}-${missedDate.day.toString().padLeft(2, '0')}_late';

    if (task.completedDates.contains(missedDateKey)) {
      return task; // Already completed late
    }

    final updatedDates = List<String>.from(task.completedDates)
      ..add(missedDateKey);
    var updatedTask = task.copyWith(completedDates: updatedDates);

    // They stay until the next day, handled by autoArchiveOldCompletedTasks().

    updatedTask = await db.saveTask(updatedTask);
    _invalidateAll();
    return updatedTask;
  }

  /// Uncomplete a task (undo completion) for a specific date (defaults to now).
  Future<Task> uncompleteTask(Task task, [DateTime? targetDate]) async {
    final db = ref.read(isarServiceProvider);
    final streakSvc = ref.read(streakServiceProvider);

    final now = targetDate ?? DateTime.now();
    final todayKey = _dateKey(DateTime(now.year, now.month, now.day));

    final updatedDates = List<String>.from(task.completedDates)
      ..remove(todayKey);
    var updatedTask = task.copyWith(completedDates: updatedDates);
    updatedTask = streakSvc.recalculate(updatedTask);
    updatedTask = await db.saveTask(updatedTask);
    _invalidateAll();
    return updatedTask;
  }

  /// Delete a task and cancel its notification.
  Future<void> deleteTask(Task task) async {
    final db = ref.read(isarServiceProvider);
    final notifSvc = ref.read(notificationServiceProvider);
    await db.deleteTask(task.id);
    await notifSvc.cancelReminder(task.id);
    _invalidateAll();
  }

  /// Save a new or updated task, optionally scheduling a notification.
  Future<Task> saveTask(Task task, {bool scheduleNotification = false}) async {
    final db = ref.read(isarServiceProvider);
    final notifSvc = ref.read(notificationServiceProvider);
    final saved = await db.saveTask(task);
    if (task.labelId != null) {
      try {
        await db.incrementLabelUsage(task.labelId!);
      } on IsarWriteException catch (e) {
        if (kDebugMode) debugPrint('[SEYAL] incrementLabelUsage failed: $e');
      }
    }
    if (scheduleNotification && task.reminderTime != null) {
      try {
        await notifSvc.scheduleReminder(saved);
      } on NotificationScheduleException catch (e) {
        if (kDebugMode) debugPrint('[SEYAL] scheduleReminder failed: $e');
        rethrow;
      }
    }
    _invalidateAll();
    return saved;
  }

  /// Persist new sort orders after drag reorder.
  Future<void> updateSortOrders(List<Task> reorderedTasks) async {
    final db = ref.read(isarServiceProvider);
    for (int i = 0; i < reorderedTasks.length; i++) {
      final t = reorderedTasks[i].copyWith(sortOrder: i);
      await db.saveTask(t);
    }
    _invalidateAll();
  }

  /// Syncs all scheduled notifications (reminders, streak alerts, digest)
  /// based on current tasks and user settings.
  Future<void> syncNotifications() async {
    final db = ref.read(isarServiceProvider);
    final settings = ref.read(settingsProvider);
    final notifSvc = NotificationService.instance;

    final allTasks = await db.getAllTasks();
    int completedToday = 0;
    int remainingToday = 0;
    final now = DateTime.now();
    final todayKey = _dateKey(now);

    for (final task in allTasks) {
      if (task.isArchived) {
        await notifSvc.cancelReminder(task.id);
        await notifSvc.cancelReminder(task.id + 10000);
        continue;
      }

      final isCompletedToday = task.completedDates.contains(todayKey);

      // 1. Task Reminders
      if (settings.taskRemindersEnabled &&
          task.reminderTime != null &&
          !isCompletedToday) {
        await notifSvc.scheduleReminder(task);
      } else {
        await notifSvc.cancelReminder(task.id);
      }

      // 2. Streak Alerts & Digest Counting
      final isScheduledToday = _isScheduledDay(task, now);
      if (isScheduledToday) {
        if (isCompletedToday) {
          completedToday++;
          await notifSvc.cancelReminder(task.id + 10000);
        } else {
          remainingToday++;
          if (settings.streakAlertsEnabled && task.currentStreak > 0) {
            await notifSvc.scheduleStreakAtRiskAlert(task);
          } else {
            await notifSvc.cancelReminder(task.id + 10000);
          }
        }
      } else {
        await notifSvc.cancelReminder(task.id + 10000);
      }
    }

    // 3. Daily Digest
    if (settings.dailyDigestEnabled) {
      await notifSvc.scheduleDailyDigest(
        completedCount: completedToday,
        remainingCount: remainingToday,
      );
    } else {
      await notifSvc.cancelReminder(99999);
    }
  }

  bool _isScheduledDay(Task task, DateTime date) {
    switch (task.repeat) {
      case 0: // once
        return _dateKey(date) == _dateKey(task.dueDate);
      case 1: // daily
        return true;
      case 2: // weekdays
        return date.weekday >= DateTime.monday &&
            date.weekday <= DateTime.friday;
      case 3: // custom
        return task.customDays.contains(date.weekday - 1);
      default:
        return false;
    }
  }

  void _invalidateAll() {
    ref.invalidate(taskListProvider);
    ref.invalidate(dailyProgressProvider);
    ref.invalidate(dailyProgressCountProvider);
    ref.invalidate(dailyScoreProvider);
    ref.invalidate(durationEstimateProvider);
    ref.invalidate(labelsProvider);
    ref.invalidate(archivedTasksProvider);
    syncNotifications(); // Automatically sync after mutations
  }
}

final taskMutationProvider =
    AsyncNotifierProvider<TaskMutationNotifier, void>(TaskMutationNotifier.new);

// ─── Helpers ──────────────────────────────────────────────────────────────────

String _dateKey(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
