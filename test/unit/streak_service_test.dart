import 'package:flutter_test/flutter_test.dart';
import 'package:seyal/core/services/streak_service.dart';
import 'package:seyal/models/task.dart';

void main() {
  const service = StreakService();

  group('StreakService', () {
    // UT-001
    test('UT-001: First completion — no previous history', () {
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 21),
        repeat: 1, // daily
      ).copyWith(completedDates: ['2026-03-21']);

      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 21, 10, 0));
      expect(result.currentStreak, 1);
      expect(result.longestStreak, 1);
    });

    // UT-002
    test('UT-002: 3 consecutive daily completions', () {
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 19),
        repeat: 1,
      ).copyWith(completedDates: ['2026-03-19', '2026-03-20', '2026-03-21']);

      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 21, 10, 0));
      expect(result.currentStreak, 3);
      expect(result.longestStreak, 3);
    });

    // UT-003
    test('UT-003: Streak broken by missed day', () {
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 19),
        repeat: 1,
      ).copyWith(completedDates: ['2026-03-19', '2026-03-21']);

      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 21, 10, 0));
      expect(result.currentStreak, 1);
      expect(result.longestStreak, 1);
    });

    // UT-004
    test('UT-004: Grace period — completed at 1:30 AM counts for previous day', () {
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 20),
        repeat: 1,
      ).copyWith(completedDates: ['2026-03-20', '2026-03-21']);

      // 2026-03-22 at 01:30 AM means effective date is 2026-03-21
      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 22, 1, 30));
      expect(result.currentStreak, 2);
    });

    // UT-005
    test('UT-005: Grace period expired — completed at 2:01 AM counts for today', () {
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 20),
        repeat: 1,
      ).copyWith(completedDates: ['2026-03-20', '2026-03-21']);

      // 2026-03-22 at 02:01 AM means effective date is 2026-03-22
      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 22, 2, 1));
      expect(result.currentStreak, 0); 
    });

    // UT-006
    test('UT-006: Weekdays-only repeat — weekend does not break streak', () {
      // 2026-03-20 is Friday. 2026-03-23 is Monday.
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 20),
        repeat: 2, // weekdays
      ).copyWith(completedDates: ['2026-03-20', '2026-03-23']);

      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 23, 10, 0));
      expect(result.currentStreak, 2);
    });

    // UT-007
    test('UT-007: Custom repeat — only Mon/Wed/Fri scheduled', () {
      // customDays: [0, 2, 4] -> Mon, Wed, Fri
      // 16 Mon, 18 Wed, 20 Fri
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 16),
        repeat: 3, // custom
        customDays: [0, 2, 4],
      ).copyWith(completedDates: ['2026-03-16', '2026-03-18', '2026-03-20']);

      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 20, 10, 0));
      expect(result.currentStreak, 3);
    });

    // UT-008
    test('UT-008: Custom repeat — missing a scheduled day breaks streak', () {
      // missing Wed
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 16),
        repeat: 3,
        customDays: [0, 2, 4],
      ).copyWith(completedDates: ['2026-03-16', '2026-03-20']);

      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 20, 10, 0));
      expect(result.currentStreak, 1);
    });

    // UT-009
    test('UT-009: longestStreak preserved when current streak drops', () {
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 1),
        repeat: 1,
      ).copyWith(longestStreak: 10, completedDates: ['2026-03-19', '2026-03-20']);

      final result = service.recalculate(task, mockNow: DateTime(2026, 3, 20, 10, 0));
      expect(result.longestStreak, 10);
      expect(result.currentStreak, 2);
    });

    // UT-010
    test('UT-010: shouldTriggerMilestone - Crosses 7-day milestone', () {
      final task = Task()..currentStreak = 7;
      expect(service.shouldTriggerMilestone(task, 6), true);
    });

    // UT-011
    test('UT-011: shouldTriggerMilestone - Already past milestone', () {
      final task = Task()..currentStreak = 8;
      expect(service.shouldTriggerMilestone(task, 7), false);
    });

    // UT-012
    test('UT-012: shouldTriggerMilestone - Non-milestone streak value', () {
      final task = Task()..currentStreak = 5;
      expect(service.shouldTriggerMilestone(task, 4), false);
    });

    // UT-013
    test('UT-013: isAtRisk - Streak active, task not done today, before 8 PM', () {
      final mockNow = DateTime(2026, 3, 21, 19, 0); // 7 PM
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 21),
        repeat: 1,
      ).copyWith(currentStreak: 5, completedDates: []);

      expect(service.isAtRisk(task, mockNow: mockNow), true);
    });

    // UT-014
    test('UT-014: isAtRisk - No active streak', () {
      final mockNow = DateTime(2026, 3, 21, 19, 0);
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 21),
        repeat: 1,
      ).copyWith(currentStreak: 0, completedDates: []);

      expect(service.isAtRisk(task, mockNow: mockNow), false);
    });

    // UT-015
    test('UT-015: isAtRisk - Task already completed today', () {
      final mockNow = DateTime(2026, 3, 21, 19, 0);
      final task = Task.create(
        taskName: 'Test',
        dueDate: DateTime(2026, 3, 21),
        repeat: 1,
      ).copyWith(currentStreak: 5, completedDates: ['2026-03-21']);

      expect(service.isAtRisk(task, mockNow: mockNow), false);
    });
  });
}
