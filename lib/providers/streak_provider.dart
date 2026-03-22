// Streak provider — helpers for streak and milestone data.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/streak_log.dart';
import 'task_provider.dart';

/// Returns all milestone logs for a given task id.
final milestoneLogsProvider =
    FutureProvider.family<List<StreakLog>, int>((ref, taskId) async {
  final db = ref.watch(isarServiceProvider);
  return db.getMilestoneLogsForTask(taskId);
});

/// Whether a milestone should show for a given task (triggered by completing).
final milestoneTriggerProvider =
    StateProvider.family<bool, int>((ref, taskId) => false);
