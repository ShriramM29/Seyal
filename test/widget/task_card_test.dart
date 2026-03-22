import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seyal/features/home/widgets/task_card.dart';
import 'package:seyal/models/task.dart';
import 'package:seyal/features/home/widgets/streak_badge.dart';
import 'package:seyal/features/home/widgets/overdue_pulse.dart';

void main() {
  group('TaskCard Widget Tests', () {
    Widget createTestedWidget(Task task) {
      return ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: TaskCard(task: task),
          ),
        ),
      );
    }

    // WT-004
    testWidgets('WT-004: Renders task name correctly', (tester) async {
      final task = Task.create(taskName: 'Morning run', dueDate: DateTime.now());
      await tester.pumpWidget(createTestedWidget(task));

      expect(find.text('Morning run'), findsOneWidget);
    });

    // WT-005
    testWidgets('WT-005: Streak badge shows correct value', (tester) async {
      final task = Task.create(taskName: 'Test', dueDate: DateTime.now())
        ..currentStreak = 5;
      await tester.pumpWidget(createTestedWidget(task));

      expect(find.byType(StreakBadge), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
    });

    // WT-006
    testWidgets('WT-006: Priority symbol matches priority level', (tester) async {
      final task = Task.create(taskName: 'Test', dueDate: DateTime.now(), priority: 2); // High
      await tester.pumpWidget(createTestedWidget(task));

      expect(find.text('★'), findsOneWidget);
    });

    // WT-007
    testWidgets('WT-007: Completed task shows strikethrough', (tester) async {
      final now = DateTime.now();
      final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      
      final task = Task.create(taskName: 'Completed Task', dueDate: now)
        ..completedDates = [todayKey]; // Completed today
        
      await tester.pumpWidget(createTestedWidget(task));

      final textWidget = tester.widget<Text>(find.text('Completed Task'));
      expect(textWidget.style?.decoration, TextDecoration.lineThrough);
    });

    // WT-008
    testWidgets('WT-008: Overdue indicator present for past-reminderTime task', (tester) async {
      final now = DateTime.now();
      final overdueTime = now.subtract(const Duration(hours: 2));
      
      final task = Task.create(
        taskName: 'Overdue Task',
        dueDate: now,
      )..reminderTime = overdueTime;
        
      await tester.pumpWidget(createTestedWidget(task));

      expect(find.byType(OverduePulse), findsOneWidget);
    });
  });
}
