// UI_SPEC.md — WeekView: 7-col 1-row strip with day cells 48×64dp.
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/neu_decoration.dart';
import 'day_dot.dart';

class WeekView extends StatelessWidget {
  final DateTime weekStart; // Monday
  final DateTime selectedDate;
  final DateTime today;
  final Map<String, int> completionData;
  final ValueChanged<DateTime> onDayTap;

  const WeekView({
    super.key,
    required this.weekStart,
    required this.selectedDate,
    required this.today,
    required this.completionData,
    required this.onDayTap,
  });

  static const _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (i) {
          final date = weekStart.add(Duration(days: i));
          final key = _dateKey(date);
          final isToday = date.year == today.year &&
              date.month == today.month &&
              date.day == today.day;
          final isSelected = date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day;
          final completed = completionData[key] ?? 0;

          return Semantics(
            label:
                '${_dayLetters[i]} ${date.day}, ${completed > 0 ? "$completed tasks completed" : "no tasks"}',
            child: GestureDetector(
              onTap: () => onDayTap(date),
              child: Container(
                width: 40,
                height: 64,
                decoration: isSelected || isToday
                    ? neuDecoration(
                        tokens: tokens,
                        style: isSelected ? NeuStyle.inset : NeuStyle.raised,
                        radius: 20,
                      )
                    : null,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _dayLetters[i],
                      style: TextStyle(
                        color: tokens.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${date.day}',
                      style: TextStyle(
                        color: isToday || isSelected
                            ? tokens.textPrimary
                            : tokens.textMuted,
                        fontSize: 15,
                        fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (completed > 0)
                      DayDot(
                        completedCount: completed,
                        state: DayDotState.partial,
                        tokens: tokens,
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
