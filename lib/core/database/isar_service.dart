import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/task.dart';
import '../../models/label.dart';
import '../../models/streak_log.dart';

/// Singleton database access service. All Isar access must go through this class.
/// Never access isar.collection<T>() directly from widgets or providers.
class IsarService {
  IsarService._();
  static final IsarService _instance = IsarService._();
  static IsarService get instance => _instance;

  late Isar _isar;

  /// Opens the Isar database. Must be called before any other method.
  /// Throws [IsarError] if database cannot be opened.
  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [TaskSchema, LabelSchema, StreakLogSchema],
      directory: dir.path,
      name: 'seyal',
    );
  }

  // ─── Task Methods ─────────────────────────────────────────────────────────

  /// Insert or update a Task. Returns the saved Task with assigned id.
  Future<Task> saveTask(Task task) async {
    try {
      await _isar.writeTxn(() async {
        await _isar.tasks.put(task);
      });
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][IsarService.saveTask] Saved taskId=${task.id}');
      }
      return task;
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint('[SEYAL][${DateTime.now()}][ERR-005][IsarService.saveTask] '
            'Isar write failed: ${e.message}');
      }
      throw IsarWriteException('ERR-005', e.message);
    }
  }

  /// Fetch a single Task by its id. Returns null if not found.
  Future<Task?> getTaskById(Id id) async {
    try {
      return await _isar.tasks.get(id);
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.getTaskById] '
            'Isar read failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  /// Return all non-archived Tasks whose dueDate matches the given date,
  /// plus all daily/weekday/custom repeat tasks scheduled on that weekday.
  Future<List<Task>> getTasksForDate(DateTime date) async {
    try {
      final dateStart = DateTime(date.year, date.month, date.day);
      final dateEnd = dateStart.add(const Duration(days: 1));
      final weekday = _isoWeekdayToCustom(date.weekday); // 0=Mon, 6=Sun

      // Get once tasks for this exact date
      final onceTasks = await _isar.tasks
          .filter()
          .isArchivedEqualTo(false)
          .repeatEqualTo(0) // once
          .dueDateBetween(dateStart, dateEnd,
              includeLower: true, includeUpper: false)
          .findAll();

      // Get daily tasks
      final dailyTasks = await _isar.tasks
          .filter()
          .isArchivedEqualTo(false)
          .repeatEqualTo(1) // daily
          .findAll();

      // Get weekday tasks (Mon–Fri = customDay 0–4)
      List<Task> weekdayTasks = [];
      if (weekday >= 0 && weekday <= 4) {
        weekdayTasks = await _isar.tasks
            .filter()
            .isArchivedEqualTo(false)
            .repeatEqualTo(2) // weekdays
            .findAll();
      }

      // Get custom repeat tasks scheduled on this weekday
      final customTasks = await _isar.tasks
          .filter()
          .isArchivedEqualTo(false)
          .repeatEqualTo(3) // custom
          .findAll();
      final filteredCustom =
          customTasks.where((t) => t.customDays.contains(weekday)).toList();

      // Combine and deduplicate by id
      final seen = <Id>{};
      final result = <Task>[];
      for (final t in [
        ...onceTasks,
        ...dailyTasks,
        ...weekdayTasks,
        ...filteredCustom
      ]) {
        if (seen.add(t.id)) result.add(t);
      }

      result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
      return result;
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.getTasksForDate] '
            'Isar read failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  /// Archives "Once" tasks whose dueDate is before today.
  Future<void> autoArchiveOldCompletedTasks() async {
    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);

      final oldTasks = await _isar.tasks
          .filter()
          .isArchivedEqualTo(false)
          .repeatEqualTo(0) // once
          .dueDateLessThan(todayStart)
          .findAll();

      if (oldTasks.isNotEmpty) {
        await _isar.writeTxn(() async {
          for (final t in oldTasks) {
            t.isArchived = true;
            await _isar.tasks.put(t);
          }
        });
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[SEYAL] autoArchiveOldCompletedTasks failed: $e');
      }
    }
  }

  /// Return all Tasks (active and archived)
  Future<List<Task>> getAllTasks() async {
    try {
      return await _isar.tasks.where().findAll();
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint('[SEYAL] Isar getAllTasks failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  /// Return all Tasks where isArchived == false.
  Future<List<Task>> getAllActiveTasks() async {
    try {
      return await _isar.tasks.filter().isArchivedEqualTo(false).findAll();
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.getAllActiveTasks] '
            'Isar read failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  /// Return all Tasks where isArchived == true, sorted by createdAt descending.
  Future<List<Task>> getArchivedTasks() async {
    try {
      final tasks =
          await _isar.tasks.filter().isArchivedEqualTo(true).findAll();
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.getArchivedTasks] '
            'Isar read failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  /// Delete Task and all associated StreakLog entries in a single transaction.
  Future<void> deleteTask(Id id) async {
    try {
      await _isar.writeTxn(() async {
        await _isar.tasks.delete(id);
        // Delete associated streak logs
        final logs =
            await _isar.streakLogs.filter().taskIdEqualTo(id).findAll();
        for (final log in logs) {
          await _isar.streakLogs.delete(log.id);
        }
      });
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][IsarService.deleteTask] Deleted taskId=$id');
      }
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-006][IsarService.deleteTask] '
            'Isar delete failed for taskId $id: ${e.message}');
      }
      throw IsarWriteException('ERR-006', e.message);
    }
  }

  // ─── Label Methods ────────────────────────────────────────────────────────

  /// Insert or update a Label.
  Future<Label> saveLabel(Label label) async {
    try {
      // Check for duplicate name (for new labels)
      if (label.id == Isar.autoIncrement) {
        final existing =
            await _isar.labels.filter().nameEqualTo(label.name).findFirst();
        if (existing != null) {
          throw IsarDuplicateException(
              'ERR-008', 'Label "${label.name}" already exists');
        }
      }
      await _isar.writeTxn(() async {
        await _isar.labels.put(label);
      });
      return label;
    } on IsarDuplicateException {
      rethrow;
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint('[SEYAL][${DateTime.now()}][ERR-007][IsarService.saveLabel] '
            'Isar label write failed: ${e.message}');
      }
      throw IsarWriteException('ERR-007', e.message);
    }
  }

  /// Return all Labels sorted by usageCount descending.
  Future<List<Label>> getAllLabels() async {
    try {
      final labels = await _isar.labels.where().findAll();
      labels.sort((a, b) => b.usageCount.compareTo(a.usageCount));
      return labels;
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.getAllLabels] '
            'Isar read failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  /// Increment Label.usageCount by 1.
  Future<void> incrementLabelUsage(Id labelId) async {
    try {
      await _isar.writeTxn(() async {
        final label = await _isar.labels.get(labelId);
        if (label != null) {
          label.usageCount += 1;
          await _isar.labels.put(label);
        }
      });
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.incrementLabelUsage] '
            'Isar write failed: ${e.message}');
      }
      throw IsarWriteException('ERR-016', e.message);
    }
  }

  // ─── StreakLog Methods ────────────────────────────────────────────────────

  /// Insert a StreakLog milestone entry.
  Future<void> saveStreakLog(StreakLog log) async {
    try {
      await _isar.writeTxn(() async {
        await _isar.streakLogs.put(log);
      });
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.saveStreakLog] '
            'Isar write failed: ${e.message}');
      }
      throw IsarWriteException('ERR-016', e.message);
    }
  }

  /// Return all StreakLog entries for a given taskId.
  Future<List<StreakLog>> getMilestoneLogsForTask(Id taskId) async {
    try {
      return await _isar.streakLogs.filter().taskIdEqualTo(taskId).findAll();
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.getMilestoneLogsForTask] '
            'Isar read failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  // ─── Calendar / Analytics ────────────────────────────────────────────────

  /// Returns a map of ISO date string → count of tasks completed that day,
  /// for the given date range (inclusive).
  Future<Map<String, int>> getCompletionDataForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final allTasks = await getAllActiveTasks();
      final result = <String, int>{};

      // Walk all dates in range
      DateTime current = DateTime(start.year, start.month, start.day);
      final endDate = DateTime(end.year, end.month, end.day);

      while (!current.isAfter(endDate)) {
        final key = _dateKey(current);
        int count = 0;
        for (final task in allTasks) {
          if (task.completedDates.contains(key)) count++;
        }
        if (count > 0) result[key] = count;
        current = current.add(const Duration(days: 1));
      }
      return result;
    } on IsarReadException {
      rethrow;
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-016][IsarService.getCompletionDataForDateRange] '
            'Isar read failed: ${e.message}');
      }
      throw IsarReadException('ERR-016', e.message);
    }
  }

  /// Delete all records from Task, Label, and StreakLog collections.
  Future<void> clearAllData() async {
    try {
      await _isar.writeTxn(() async {
        await _isar.tasks.clear();
        await _isar.labels.clear();
        await _isar.streakLogs.clear();
      });
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][IsarService.clearAllData] All data cleared');
      }
    } on IsarError catch (e) {
      if (kDebugMode) {
        debugPrint(
            '[SEYAL][${DateTime.now()}][ERR-015][IsarService.clearAllData] '
            'Isar reset failed: ${e.message}');
      }
      throw IsarWriteException('ERR-015', e.message);
    }
  }

  // ─── Export/Import Data (FL-013, FL-014) ──────────────────────────────────

  /// Exports all app data (Tasks, Labels, StreakLogs) to a JSON string.
  Future<String> exportData() async {
    final tasks = await _isar.tasks.where().findAll();
    final labels = await _isar.labels.where().findAll();
    final streakLogs = await _isar.streakLogs.where().findAll();

    final exportMap = {
      'exportedAt': DateTime.now().toIso8601String(),
      'appVersion': '1.0.0',
      'tasks': tasks
          .map((t) => {
                'id': t.id,
                'taskName': t.taskName,
                'notes': t.notes,
                'durationMinutes': t.durationMinutes,
                'labelId': t.labelId,
                'priority': t.priority,
                'reminderTime': t.reminderTime?.toIso8601String(),
                'dueDate': t.dueDate.toIso8601String(),
                'repeat': t.repeat,
                'customDays': t.customDays,
                'completedDates': t.completedDates,
                'currentStreak': t.currentStreak,
                'longestStreak': t.longestStreak,
                'sortOrder': t.sortOrder,
                'isArchived': t.isArchived,
                'isCopiedToTomorrow': t.isCopiedToTomorrow,
                'createdAt': t.createdAt.toIso8601String(),
              })
          .toList(),
      'labels': labels
          .map((l) => {
                'id': l.id,
                'name': l.name,
                'opacityTier': l.opacityTier,
                'usageCount': l.usageCount,
                'createdAt': l.createdAt.toIso8601String(),
              })
          .toList(),
      'streakLogs': streakLogs
          .map((s) => {
                'id': s.id,
                'taskId': s.taskId,
                'milestoneDays': s.milestoneDays,
                'achievedAt': s.achievedAt.toIso8601String(),
              })
          .toList(),
    };

    return jsonEncode(exportMap);
  }

  /// Imports data from a JSON string, clearing all existing data to prevent merges.
  Future<void> importData(String jsonString) async {
    try {
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      if (!data.containsKey('tasks') ||
          !data.containsKey('labels') ||
          !data.containsKey('streakLogs')) {
        throw const FormatException(
            'Invalid Seyal export format: Missing keys');
      }

      final tasksList = data['tasks'] as List<dynamic>;
      final labelsList = data['labels'] as List<dynamic>;
      final streakLogsList = data['streakLogs'] as List<dynamic>;

      final tasks = tasksList.map((t) {
        final task = Task()
          ..id = (t['id'] as num).toInt()
          ..taskName = t['taskName'] as String
          ..notes = t['notes'] as String?
          ..durationMinutes = (t['durationMinutes'] as num?)?.toInt()
          ..labelId = (t['labelId'] as num?)?.toInt()
          ..priority = (t['priority'] as num).toInt()
          ..dueDate = DateTime.parse(t['dueDate'] as String)
          ..repeat = (t['repeat'] as num).toInt()
          ..customDays = (t['customDays'] as List<dynamic>)
              .map((e) => (e as num).toInt())
              .toList()
          ..completedDates = (t['completedDates'] as List<dynamic>)
              .map((e) => e as String)
              .toList()
          ..currentStreak = (t['currentStreak'] as num).toInt()
          ..longestStreak = (t['longestStreak'] as num).toInt()
          ..sortOrder = (t['sortOrder'] as num).toInt()
          ..isArchived = t['isArchived'] as bool
          ..isCopiedToTomorrow = t['isCopiedToTomorrow'] as bool
          ..createdAt = DateTime.parse(t['createdAt'] as String);

        if (t['reminderTime'] != null) {
          task.reminderTime = DateTime.parse(t['reminderTime'] as String);
        }
        return task;
      }).toList();

      final labels = labelsList.map((l) {
        return Label()
          ..id = (l['id'] as num).toInt()
          ..name = l['name'] as String
          ..opacityTier = (l['opacityTier'] as num).toInt()
          ..usageCount = (l['usageCount'] as num).toInt()
          ..createdAt = DateTime.parse(l['createdAt'] as String);
      }).toList();

      final streaks = streakLogsList.map((s) {
        return StreakLog()
          ..id = (s['id'] as num).toInt()
          ..taskId = (s['taskId'] as num).toInt()
          ..milestoneDays = (s['milestoneDays'] as num).toInt()
          ..achievedAt = DateTime.parse(s['achievedAt'] as String);
      }).toList();

      await _isar.writeTxn(() async {
        await _isar.clear();
        await _isar.tasks.putAll(tasks);
        await _isar.labels.putAll(labels);
        await _isar.streakLogs.putAll(streaks);
      });
    } catch (e) {
      if (kDebugMode) debugPrint('[SEYAL] JSON Import failed: $e');
      throw FormatException('Invalid file format: $e');
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Converts Dart weekday (1=Mon, 7=Sun) to custom (0=Mon, 6=Sun).
  static int _isoWeekdayToCustom(int isoWeekday) => isoWeekday - 1;
}

// ─── Typed Exception Classes ────────────────────────────────────────────────

class IsarWriteException implements Exception {
  final String errorCode;
  final String message;
  const IsarWriteException(this.errorCode, this.message);

  @override
  String toString() => 'IsarWriteException[$errorCode]: $message';
}

class IsarReadException implements Exception {
  final String errorCode;
  final String message;
  const IsarReadException(this.errorCode, this.message);

  @override
  String toString() => 'IsarReadException[$errorCode]: $message';
}

class IsarDuplicateException implements Exception {
  final String errorCode;
  final String message;
  const IsarDuplicateException(this.errorCode, this.message);

  @override
  String toString() => 'IsarDuplicateException[$errorCode]: $message';
}
