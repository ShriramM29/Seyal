import 'package:flutter_test/flutter_test.dart';
import 'package:seyal/core/services/smart_sort_service.dart';
import 'package:seyal/models/task.dart';

void main() {
  const service = SmartSortService();

  group('SmartSortService', () {
    // UT-016
    test('UT-016: Incomplete tasks sort before complete tasks', () {
      final mockNow = DateTime(2026, 3, 21, 10, 0);
      const todayKey = '2026-03-21';

      final completeA = Task.create(taskName: 'A', dueDate: mockNow)
          ..completedDates = [todayKey];
      final incompleteB = Task.create(taskName: 'B', dueDate: mockNow);
      final incompleteC = Task.create(taskName: 'C', dueDate: mockNow);

      final tasks = [completeA, incompleteB, incompleteC];
      final result = service.sort(tasks, mockNow: mockNow);

      expect(result.length, 3);
      expect(result[0].taskName == 'B' || result[0].taskName == 'C', true);
      expect(result[1].taskName == 'B' || result[1].taskName == 'C', true);
      expect(result[2].taskName, 'A'); // Complete task is last
    });

    // UT-017
    test('UT-017: High priority sorts above low priority (both incomplete)', () {
      final mockNow = DateTime(2026, 3, 21, 10, 0);

      final lowTask = Task.create(taskName: 'Low', dueDate: mockNow, priority: 0); // low
      final highTask = Task.create(taskName: 'High', dueDate: mockNow, priority: 2); // high

      final tasks = [lowTask, highTask];
      final result = service.sort(tasks, mockNow: mockNow);

      expect(result[0].taskName, 'High');
      expect(result[1].taskName, 'Low');
    });

    // UT-018
    test('UT-018: Overdue task sorts above non-overdue same priority', () {
      final mockNow = DateTime(2026, 3, 21, 12, 0); // 12 PM

      // reminderTime 2 hours ago = 10 AM (Overdue)
      final overdueTask = Task.create(
        taskName: 'Overdue',
        dueDate: mockNow,
        priority: 1, // medium
      )..reminderTime = DateTime(2026, 3, 21, 10, 0);

      // reminderTime 2 hours from now = 2 PM (Not overdue)
      final notOverdueTask = Task.create(
        taskName: 'Not Overdue',
        dueDate: mockNow,
        priority: 1, // medium
      )..reminderTime = DateTime(2026, 3, 21, 14, 0);

      final tasks = [notOverdueTask, overdueTask];
      final result = service.sort(tasks, mockNow: mockNow);

      expect(result[0].taskName, 'Overdue');
      expect(result[1].taskName, 'Not Overdue');
    });

    // UT-019
    test('UT-019: At-risk streak task sorts above same-priority non-at-risk', () {
      final mockNow = DateTime(2026, 3, 21, 19, 0); // 7 PM -> at risk threshold

      // Streak at risk: currentStreak > 0, before 8 PM, not done today
      // Wait, isAtRisk logic checks if it's scheduled for today
      final atRiskTask = Task.create(
        taskName: 'At Risk',
        dueDate: DateTime(2026, 3, 21),
        priority: 1,
        repeat: 1, // daily
      )..currentStreak = 5;

      final notAtRiskTask = Task.create(
        taskName: 'Not At Risk',
        dueDate: DateTime(2026, 3, 21),
        priority: 1,
        repeat: 1, // daily
      )..currentStreak = 0; // Not at risk

      final tasks = [notAtRiskTask, atRiskTask];
      final result = service.sort(tasks, mockNow: mockNow);

      expect(result[0].taskName, 'At Risk');
      expect(result[1].taskName, 'Not At Risk');
    });

    // UT-020
    test('UT-020: Sort does not mutate input list', () {
      final mockNow = DateTime(2026, 3, 21, 10, 0);

      final t1 = Task.create(taskName: '1', dueDate: mockNow, priority: 0);
      final t2 = Task.create(taskName: '2', dueDate: mockNow, priority: 2);
      final t3 = Task.create(taskName: '3', dueDate: mockNow, priority: 1);

      final originalList = [t1, t2, t3];
      final copyList = List<Task>.from(originalList); // manual copy for comparison

      final sorted = service.sort(originalList, mockNow: mockNow);

      // Verify original didn't change order
      expect(originalList[0].taskName, copyList[0].taskName);
      expect(originalList[1].taskName, copyList[1].taskName);
      expect(originalList[2].taskName, copyList[2].taskName);

      // Verify returned list is actually sorted (High, Medium, Low)
      expect(sorted[0].taskName, '2');
      expect(sorted[1].taskName, '3');
      expect(sorted[2].taskName, '1');
    });
  });
}
