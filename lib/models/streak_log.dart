// SCHEMA.md — StreakLog collection.
import 'package:isar/isar.dart';

part 'streak_log.g.dart';

@collection
class StreakLog {
  Id id = Isar.autoIncrement;

  @Index()
  late int taskId;

  /// The milestone reached: 7, 30, or 100
  late int milestoneDays;

  late DateTime achievedAt;

  StreakLog();

  factory StreakLog.create({
    required int taskId,
    required int milestoneDays,
  }) {
    return StreakLog()
      ..taskId = taskId
      ..milestoneDays = milestoneDays
      ..achievedAt = DateTime.now();
  }
}
