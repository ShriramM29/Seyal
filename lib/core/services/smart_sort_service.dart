// API_SPEC.md Section 5 — SmartSortService: pure function sort.
import '../../models/task.dart';
import 'streak_service.dart';

/// Pure stateless smart sort service.
/// Returns a new sorted list — does not mutate input.
class SmartSortService {
  const SmartSortService();

  static const _streakService = StreakService();

  /// Sort tasks for display.
  /// Algorithm (from API_SPEC.md):
  ///   1. Incomplete tasks before complete tasks
  ///   2. Among incomplete: composite score descending:
  ///      - priorityWeight: high=30, medium=20, low=10
  ///      - timeProximity: within next 2 hours = +20
  ///      - streakAtRisk: isAtRisk == true = +15
  ///      - overdue: past reminderTime = +25
  ///   3. Among complete: by completedAt time descending (most recently completed first)
  List<Task> sort(List<Task> tasks, {DateTime? mockNow}) {
    // Create a copy — do not mutate input.
    final copy = List<Task>.from(tasks);

    final now = mockNow ?? DateTime.now();
    final todayKey = _dateKey(now);

    // Separate complete vs incomplete for today.
    final incomplete = <Task>[];
    final complete = <Task>[];
    for (final t in copy) {
      if (t.completedDates.contains(todayKey)) {
        complete.add(t);
      } else {
        incomplete.add(t);
      }
    }

    // Score incomplete tasks.
    incomplete.sort((a, b) {
      final scoreA = _score(a, now);
      final scoreB = _score(b, now);
      return scoreB.compareTo(scoreA);
    });

    // Sort complete tasks by most recently completed.
    complete.sort((a, b) {
      // Most recently added to completedDates first.
      // Use the task's last completedDate entry as a proxy.
      final lastA = a.completedDates.isNotEmpty ? a.completedDates.last : '';
      final lastB = b.completedDates.isNotEmpty ? b.completedDates.last : '';
      return lastB.compareTo(lastA);
    });

    return [...incomplete, ...complete];
  }

  int _score(Task task, DateTime now) {
    int score = 0;

    // Priority weight
    switch (task.priority) {
      case 2:
        score += 30; // high
        break;
      case 1:
        score += 20; // medium
        break;
      default:
        score += 10; // low
    }

    // Time proximity: reminderTime within next 2 hours
    if (task.reminderTime != null) {
      final reminder = task.reminderTime!;
      final reminderToday = DateTime(
        now.year,
        now.month,
        now.day,
        reminder.hour,
        reminder.minute,
      );
      final diff = reminderToday.difference(now);
      if (diff.isNegative) {
        // Overdue
        score += 25;
      } else if (diff.inMinutes <= 120) {
        // Within next 2 hours
        score += 20;
      }
    }

    // Streak at risk
    if (_streakService.isAtRisk(task, mockNow: now)) {
      score += 15;
    }

    return score;
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
