// API_SPEC.md Section 6 — OnboardingService.
// DEC-012 — Insert sample tasks on first launch from assets/onboarding/sample_tasks.json.
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../../models/task.dart';
import '../../models/label.dart';
import '../database/isar_service.dart';

/// Inserts sample tasks from assets on first launch.
class OnboardingService {
  const OnboardingService();

  /// Load sample_tasks.json, parse Tasks and Labels, insert into Isar.
  /// If JSON parse fails: debugPrint only, does NOT crash app.
  Future<void> insertSampleTasks() async {
    try {
      final jsonString =
          await rootBundle.loadString('assets/onboarding/sample_tasks.json');
      final data = json.decode(jsonString) as Map<String, dynamic>;

      final db = IsarService.instance;

      // Insert labels first
      final rawLabels = data['labels'] as List<dynamic>? ?? [];
      for (final raw in rawLabels) {
        final label = Label.create(
          name: raw['name'] as String,
          opacityTier: raw['opacityTier'] as int? ?? 3,
        );
        label.usageCount = raw['usageCount'] as int? ?? 0;
        try {
          await db.saveLabel(label);
        } on IsarDuplicateException {
          // Already exists — ignore on reinstall
        }
      }

      // Reload labels to get assigned ids
      final labels = await db.getAllLabels();
      final labelByName = {for (final l in labels) l.name: l};

      // Insert tasks
      final rawTasks = data['tasks'] as List<dynamic>? ?? [];
      int sortIndex = 0;
      for (final raw in rawTasks) {
        final labelName = raw['labelName'] as String?;
        final label = labelName != null ? labelByName[labelName] : null;

        final today = DateTime.now();
        final todayDate = DateTime(today.year, today.month, today.day);

        DateTime? reminderTime;
        final reminderStr = raw['reminderTime'] as String?;
        if (reminderStr != null) {
          final parts = reminderStr.split(':');
          if (parts.length == 2) {
            reminderTime = DateTime(
              todayDate.year,
              todayDate.month,
              todayDate.day,
              int.parse(parts[0]),
              int.parse(parts[1]),
            );
          }
        }

        final task = Task.create(
          taskName: raw['taskName'] as String,
          labelId: label?.id,
          priority: raw['priority'] as int? ?? 1,
          reminderTime: reminderTime,
          dueDate: todayDate,
          repeat: raw['repeat'] as int? ?? 0,
          sortOrder: sortIndex++,
        );
        task.currentStreak = raw['currentStreak'] as int? ?? 0;
        task.longestStreak = raw['currentStreak'] as int? ?? 0;

        await db.saveTask(task);
      }

      if (kDebugMode) {
        debugPrint(
            '[SEYAL][OnboardingService] Sample tasks inserted successfully.');
      }
    } on FormatException catch (e) {
      if (kDebugMode) {
        debugPrint('[SEYAL][OnboardingService] JSON parse failed: $e');
      }
      // Do NOT crash — app continues with empty state.
    } on Exception catch (e) {
      if (kDebugMode) {
        debugPrint('[SEYAL][OnboardingService] Unexpected error: $e');
      }
    }
  }
}
