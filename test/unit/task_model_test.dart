import 'package:flutter_test/flutter_test.dart';
import 'package:seyal/models/task.dart';

void main() {
  group('Task Validation', () {
    // UT-021
    test('UT-021: Empty task name', () {
      final task = Task.create(taskName: '   ', dueDate: DateTime.now());
      final error = Task.validate(task);
      expect(error, startsWith('ERR-001'));
    });

    // UT-022
    test('UT-022: Task name over 200 characters', () {
      final task = Task.create(taskName: 'A' * 201, dueDate: DateTime.now());
      final error = Task.validate(task);
      expect(error, startsWith('ERR-002'));
    });

    // UT-023
    test('UT-023: Custom repeat with empty customDays', () {
      final task = Task.create(
        taskName: 'Valid Name',
        dueDate: DateTime.now(),
        repeat: 3, // custom
        customDays: [], // empty
      );
      final error = Task.validate(task);
      expect(error, startsWith('ERR-003'));
    });

    // UT-024
    test('UT-024: Notes over 1000 characters', () {
      final task = Task.create(
        taskName: 'Valid Name',
        dueDate: DateTime.now(),
        notes: 'B' * 1001,
      );
      final error = Task.validate(task);
      expect(error, startsWith('ERR-004'));
    });

    // UT-025
    test('UT-025: All fields valid', () {
      final task = Task.create(
        taskName: 'Run',
        priority: 1,
        repeat: 0,
        dueDate: DateTime.now(),
      );
      final error = Task.validate(task);
      expect(error, isNull);
    });
  });
}
