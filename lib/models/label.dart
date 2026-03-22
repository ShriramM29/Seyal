// SCHEMA.md — Label collection.
import 'package:isar/isar.dart';

part 'label.g.dart';

@collection
class Label {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: false)
  late String name;

  /// Monochrome opacity level 1–5 (1=faint, 5=bold)
  late int opacityTier;

  late int usageCount;

  late DateTime createdAt;

  Label();

  factory Label.create({
    required String name,
    int opacityTier = 3,
  }) {
    return Label()
      ..name = name
      ..opacityTier = opacityTier.clamp(1, 5)
      ..usageCount = 0
      ..createdAt = DateTime.now();
  }

  /// Returns opacity value (0.0–1.0) for the chip based on opacityTier.
  double get chipOpacity {
    switch (opacityTier) {
      case 1:
        return 0.20;
      case 2:
        return 0.40;
      case 3:
        return 0.60;
      case 4:
        return 0.80;
      case 5:
        return 1.00;
      default:
        return 0.60;
    }
  }

  Label copyWith({
    String? name,
    int? opacityTier,
    int? usageCount,
  }) {
    final l = Label()
      ..id = id
      ..name = name ?? this.name
      ..opacityTier = (opacityTier ?? this.opacityTier).clamp(1, 5)
      ..usageCount = usageCount ?? this.usageCount
      ..createdAt = createdAt;
    return l;
  }
}
