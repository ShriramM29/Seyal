// API_SPEC.md Section 4 — StreakService: pure stateless service with 3 methods.
// SCHEMA.md Section 7 — Streak calculation rules.
import '../../models/task.dart';

/// Constant: milestone day thresholds.
const List<int> kMilestoneDays = [7, 30, 100];

/// Constant: grace period hour (2 AM).
const int kGracePeriodHour = 2;

/// Pure stateless streak calculation service.
/// No Isar access, no async, no side effects.
class StreakService {
  const StreakService();

  /// Recalculate currentStreak and longestStreak for the given task.
  /// Returns a new Task object with updated streak fields.
  /// Does NOT save to Isar — caller is responsible for saving.
  Task recalculate(Task task, {DateTime? mockNow}) {
    if (task.completedDates.isEmpty) {
      return task.copyWith(currentStreak: 0);
    }

    // Parse and sort completed dates ascending.
    final completedDateTimes = task.completedDates
        .map(_parseDateKey)
        .whereType<DateTime>()
        .toList()
      ..sort();

    // Determine effective "today" — respect grace period.
    final now = mockNow ?? DateTime.now();
    final effectiveToday = now.hour < kGracePeriodHour
        ? DateTime(now.year, now.month, now.day - 1)
        : DateTime(now.year, now.month, now.day);

    // Walk backward from effectiveToday counting consecutive scheduled days.
    int streak = 0;
    DateTime checkDate = effectiveToday;

    while (true) {
      if (!_isScheduledDay(task, checkDate)) {
        // Skip non-scheduled days (e.g. weekends for weekday repeat).
        checkDate = checkDate.subtract(const Duration(days: 1));
        // Safety: stop if we go back more than 2 years
        if (effectiveToday.difference(checkDate).inDays > 730) break;
        continue;
      }

      final key = _dateToKey(checkDate);
      if (completedDateTimes.any((d) => _dateToKey(d) == key)) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        // Miss found — stop counting.
        break;
      }
    }

    final newLongest =
        streak > task.longestStreak ? streak : task.longestStreak;

    return task.copyWith(
      currentStreak: streak,
      longestStreak: newLongest,
    );
  }

  /// Returns true if task.currentStreak has crossed a milestone in kMilestoneDays
  /// that was not already crossed (previousStreak was below the milestone).
  bool shouldTriggerMilestone(Task task, int previousStreak) {
    for (final milestone in kMilestoneDays) {
      if (previousStreak < milestone && task.currentStreak >= milestone) {
        return true;
      }
    }
    return false;
  }

  /// Returns true if:
  /// - task has an active streak (currentStreak > 0)
  /// - task is scheduled for today
  /// - task has NOT been completed today
  /// - current time is before 8:00 PM
  bool isAtRisk(Task task, {DateTime? mockNow}) {
    if (task.currentStreak <= 0) return false;

    final now = mockNow ?? DateTime.now();
    if (now.hour >= 20) return false; // Past 8PM

    final today = DateTime(now.year, now.month, now.day);
    if (!_isScheduledDay(task, today)) return false;

    final todayKey = _dateToKey(today);
    if (task.completedDates.contains(todayKey)) return false;

    return true;
  }

  // ─── Private helpers ─────────────────────────────────────────────────────

  bool _isScheduledDay(Task task, DateTime date) {
    switch (task.repeat) {
      case 0: // once — scheduled only on dueDate
        return _dateToKey(date) == _dateToKey(task.dueDate);
      case 1: // daily — every day
        return true;
      case 2: // weekdays — Mon–Fri
        return date.weekday >= DateTime.monday &&
            date.weekday <= DateTime.friday;
      case 3: // custom
        final customDay = date.weekday - 1; // 0=Mon … 6=Sun
        return task.customDays.contains(customDay);
      default:
        return false;
    }
  }

  static String _dateToKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static DateTime? _parseDateKey(String key) {
    try {
      final parts = key.split('-');
      if (parts.length != 3) return null;
      return DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
    } on FormatException {
      return null;
    }
  }
}
