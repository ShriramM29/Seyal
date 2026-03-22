// UI_SPEC.md — MonthGrid: 7-col full-month calendar.
// 40×40 day cells, today highlighted, day dots, tappable.
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/neu_decoration.dart';
import 'day_dot.dart';

class MonthGrid extends StatelessWidget {
  final DateTime displayMonth;
  final DateTime selectedDate;
  final DateTime today;
  final Map<String, int> completionData;
  final ValueChanged<DateTime> onDayTap;
  final ValueChanged<DateTime> onMonthChanged;

  const MonthGrid({
    super.key,
    required this.displayMonth,
    required this.selectedDate,
    required this.today,
    required this.completionData,
    required this.onDayTap,
    required this.onMonthChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;

    // First day of the month
    final firstDay = DateTime(displayMonth.year, displayMonth.month, 1);
    // Weekday of first day (1=Mon, 7=Sun → 0-indexed for grid)
    final firstWeekday = firstDay.weekday - 1; // 0=Mon, 6=Sun
    final daysInMonth =
        DateUtils.getDaysInMonth(displayMonth.year, displayMonth.month);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Month nav header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: tokens.textPrimary),
                onPressed: () => onMonthChanged(
                  DateTime(displayMonth.year, displayMonth.month - 1),
                ),
              ),
              Text(
                _monthYear(displayMonth),
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Syne',
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: tokens.textPrimary),
                onPressed: () => onMonthChanged(
                  DateTime(displayMonth.year, displayMonth.month + 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Day-of-week headers
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map((d) => SizedBox(
                      width: 40,
                      child: Center(
                        child: Text(d,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            )),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          // Day grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: firstWeekday + daysInMonth,
            itemBuilder: (ctx, index) {
              if (index < firstWeekday) return const SizedBox.shrink();
              final day = index - firstWeekday + 1;
              final date = DateTime(displayMonth.year, displayMonth.month, day);
              final key = _dateKey(date);
              final isToday = _sameDay(date, today);
              final isSelected = _sameDay(date, selectedDate);
              final completedCount = completionData[key] ?? 0;

              return Semantics(
                label:
                    '${date.day} ${_monthYear(date)}, ${completedCount > 0 ? "$completedCount tasks completed" : "no tasks"}',
                child: GestureDetector(
                  onTap: () => onDayTap(date),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: isSelected || isToday
                        ? neuDecoration(
                            tokens: tokens,
                            style:
                                isSelected ? NeuStyle.inset : NeuStyle.raised,
                            radius: 20,
                          )
                        : null,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          '$day',
                          style: TextStyle(
                            color: isToday || isSelected
                                ? tokens.textPrimary
                                : tokens.textMuted,
                            fontSize: 13,
                            fontWeight:
                                isToday ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                        if (completedCount > 0)
                          Positioned(
                            bottom: 4,
                            child: DayDot(
                              completedCount: completedCount,
                              state: _dotState(date, completedCount),
                              tokens: tokens,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  DayDotState _dotState(DateTime date, int completedCount) {
    if (completedCount == 0) return DayDotState.none;
    if (date.isAfter(today)) return DayDotState.none;
    return DayDotState.partial;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  static String _monthYear(DateTime d) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}
