// SCHEMA.md — Task collection. All fields exactly as specified.
import 'package:isar/isar.dart';

part 'task.g.dart';

/// Priority levels for a task. Values stored as int: 0=low, 1=medium, 2=high.
enum PriorityLevel {
  low, // 0
  medium, // 1
  high, // 2
}

/// Repeat types for a task. Values stored as int: 0=once, 1=daily, 2=weekdays, 3=custom.
enum RepeatType {
  once, // 0
  daily, // 1
  weekdays, // 2
  custom, // 3
}

@collection
class Task {
  Id id = Isar.autoIncrement;

  late String taskName;

  String? notes;

  int? durationMinutes;

  @Index()
  int? labelId;

  /// 0=low, 1=medium, 2=high
  @Index()
  late int priority;

  DateTime? reminderTime;

  @Index()
  late DateTime dueDate;

  /// 0=once, 1=daily, 2=weekdays, 3=custom
  late int repeat;

  late List<int> customDays;

  late List<String> completedDates;

  late int currentStreak;

  late int longestStreak;

  @Index()
  late int sortOrder;

  @Index()
  late bool isArchived;

  late bool isCopiedToTomorrow;

  late DateTime createdAt;

  Task();

  factory Task.create({
    required String taskName,
    String? notes,
    int? durationMinutes,
    int? labelId,
    int priority = 1,
    DateTime? reminderTime,
    required DateTime dueDate,
    int repeat = 0,
    List<int>? customDays,
    int sortOrder = 0,
  }) {
    return Task()
      ..taskName = taskName
      ..notes = notes
      ..durationMinutes = durationMinutes
      ..labelId = labelId
      ..priority = priority
      ..reminderTime = reminderTime
      ..dueDate = dueDate
      ..repeat = repeat
      ..customDays = customDays ?? []
      ..completedDates = []
      ..currentStreak = 0
      ..longestStreak = 0
      ..sortOrder = sortOrder
      ..isArchived = false
      ..isCopiedToTomorrow = false
      ..createdAt = DateTime.now();
  }

  /// Returns PriorityLevel enum from int field.
  @ignore
  PriorityLevel get priorityLevel => PriorityLevel.values[priority.clamp(0, 2)];

  /// Returns RepeatType enum from int field.
  @ignore
  RepeatType get repeatType => RepeatType.values[repeat.clamp(0, 3)];

  /// True if this task is completed on the given date (ISO date string key).
  bool isCompletedOn(DateTime date) {
    final key = _dateKey(date);
    return completedDates.contains(key);
  }

  /// Returns today's effective date string key.
  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  /// Creates a copy with updated fields. Used to avoid mutating state directly.
  Task copyWith({
    String? taskName,
    String? notes,
    int? durationMinutes,
    int? labelId,
    bool clearLabelId = false,
    int? priority,
    DateTime? reminderTime,
    bool clearReminderTime = false,
    DateTime? dueDate,
    int? repeat,
    List<int>? customDays,
    List<String>? completedDates,
    int? currentStreak,
    int? longestStreak,
    int? sortOrder,
    bool? isArchived,
    bool? isCopiedToTomorrow,
  }) {
    final t = Task()
      ..id = id
      ..taskName = taskName ?? this.taskName
      ..notes = notes ?? this.notes
      ..durationMinutes = durationMinutes ?? this.durationMinutes
      ..labelId = clearLabelId ? null : (labelId ?? this.labelId)
      ..priority = priority ?? this.priority
      ..reminderTime =
          clearReminderTime ? null : (reminderTime ?? this.reminderTime)
      ..dueDate = dueDate ?? this.dueDate
      ..repeat = repeat ?? this.repeat
      ..customDays = customDays ?? List.from(this.customDays)
      ..completedDates = completedDates ?? List.from(this.completedDates)
      ..currentStreak = currentStreak ?? this.currentStreak
      ..longestStreak = longestStreak ?? this.longestStreak
      ..sortOrder = sortOrder ?? this.sortOrder
      ..isArchived = isArchived ?? this.isArchived
      ..isCopiedToTomorrow = isCopiedToTomorrow ?? this.isCopiedToTomorrow
      ..createdAt = createdAt;
    return t;
  }

  /// Validates a task for business constraints.
  /// Returns an error code string if invalid, or null if valid.
  static String? validate(Task task) {
    if (task.taskName.trim().isEmpty) {
      return 'ERR-001: Task name cannot be empty.';
    }
    if (task.taskName.length > 200) {
      return 'ERR-002: Task name cannot exceed 200 characters.';
    }
    if (task.repeat == 3 && task.customDays.isEmpty) {
      return 'ERR-003: Custom repeat requires at least one day selected.';
    }
    if (task.notes != null && task.notes!.length > 1000) {
      return 'ERR-004: Notes cannot exceed 1000 characters.';
    }
    return null;
  }
}
