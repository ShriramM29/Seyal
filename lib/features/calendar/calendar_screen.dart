// Calendar screen — Month/Week view toggle, day tap → detail, bar chart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neu_decoration.dart';
import '../../providers/task_provider.dart';
import '../../providers/settings_provider.dart';
import 'widgets/month_grid.dart';
import 'widgets/week_view.dart';
import 'widgets/week_bar_chart.dart';
import '../../models/label.dart';
import '../home/widgets/task_card.dart';
import '../task_form/task_form_screen.dart';

/// Provider: date range key → completion count map.
final completionDataProvider =
    FutureProvider.family<Map<String, int>, _DateRange>((ref, range) async {
  final db = ref.watch(isarServiceProvider);
  return db.getCompletionDataForDateRange(range.start, range.end);
});

/// Immutable date range param for the provider.
class _DateRange {
  final DateTime start;
  final DateTime end;
  const _DateRange(this.start, this.end);

  @override
  bool operator ==(Object other) =>
      other is _DateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  bool _isMonthView = true;
  DateTime _selectedDate = _today();
  DateTime _displayMonth = _today();

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  AppColorTokens get _tokens => Theme.of(context).extension<AppColorTokens>()!;

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens;
    final today = _today();

    // Week span (Mon–Sun) containing the selected date
    final weekStart =
        _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    final weekEnd = weekStart.add(const Duration(days: 6));
    final range = _DateRange(weekStart, weekEnd);

    final completionAsync = ref.watch(completionDataProvider(range));

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + toggle
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Calendar',
                    style: TextStyle(
                      color: tokens.textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Syne',
                    ),
                  ),
                ),
                _buildViewToggle(tokens),
              ],
            ),
          ),

          // Calendar grid
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: neuDecoration(
                  tokens: tokens, style: NeuStyle.inset, radius: 30),
              child: _isMonthView
                  ? MonthGrid(
                      displayMonth: _displayMonth,
                      selectedDate: _selectedDate,
                      today: today,
                      completionData: completionAsync.asData?.value ?? {},
                      onDayTap: (date) {
                        setState(() {
                          _selectedDate = date;
                          _isMonthView = false;
                        });
                        ref.read(selectedDateProvider.notifier).state = date;
                      },
                      onMonthChanged: (month) =>
                          setState(() => _displayMonth = month),
                    )
                  : WeekView(
                      weekStart: weekStart,
                      selectedDate: _selectedDate,
                      today: today,
                      completionData: completionAsync.asData?.value ?? {},
                      onDayTap: (date) {
                        setState(() => _selectedDate = date);
                        ref.read(selectedDateProvider.notifier).state = date;
                      },
                    ),
            ),
          ),

          const SizedBox(height: 12),

          // Bar chart
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: WeekBarChart(
              weekStart: weekStart,
              completionData: completionAsync.asData?.value ?? {},
              animationsEnabled:
                  ref.watch(settingsProvider).animationsEnabled &&
                      !MediaQuery.of(context).disableAnimations,
            ),
          ),

          const SizedBox(height: 12),

          // Day detail below
          Expanded(
            child: _DayDetail(selectedDate: _selectedDate, tokens: tokens),
          ),
        ],
      ),
    );
  }

  Widget _buildViewToggle(AppColorTokens tokens) {
    return Row(
      children: [
        _TogglePill(
            label: 'Month',
            selected: _isMonthView,
            tokens: tokens,
            onTap: () => setState(() => _isMonthView = true)),
        const SizedBox(width: 8),
        _TogglePill(
            label: 'Week',
            selected: !_isMonthView,
            tokens: tokens,
            onTap: () => setState(() => _isMonthView = false)),
      ],
    );
  }
}

// ─── View toggle pill ─────────────────────────────────────────────────────────

class _TogglePill extends StatelessWidget {
  final String label;
  final bool selected;
  final AppColorTokens tokens;
  final VoidCallback onTap;

  const _TogglePill({
    required this.label,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: neuDecoration(
          tokens: tokens,
          style: selected ? NeuStyle.inset : NeuStyle.raised,
          radius: 20,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: tokens.textPrimary,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

// ─── Day detail ───────────────────────────────────────────────────────────────

class _DayDetail extends ConsumerWidget {
  final DateTime selectedDate;
  final AppColorTokens tokens;

  const _DayDetail({required this.selectedDate, required this.tokens});

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListProvider);
    final labelsAsync = ref.watch(labelsProvider);

    final labels = {
      for (final l in labelsAsync.asData?.value ?? <Label>[]) l.id: l
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(
            _formatDate(selectedDate),
            style: TextStyle(
              color: tokens.textMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: tasksAsync.when(
            data: (tasks) {
              if (tasks.isEmpty) {
                return Center(
                  child: Text('No tasks this day',
                      style: TextStyle(color: tokens.textMuted)),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: tasks.length,
                itemBuilder: (_, i) {
                  final t = tasks[i];
                  final label = t.labelId != null ? labels[t.labelId] : null;

                  return TaskCard(
                    key: ValueKey(t.id),
                    task: t,
                    label: label,
                    readOnly: false,
                    onEdit: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => TaskFormScreen(task: t),
                      ));
                    },
                  );
                },
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(
                  color: tokens.textPrimary, strokeWidth: 2),
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
