// UI_SPEC.md — HomeScreen. ReorderableListView with task cards, FAB, empty state,
// ClockHeader at top. Drag reorder saves sortOrder batch.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neu_decoration.dart';
import '../../models/task.dart';
import '../../models/label.dart';
import '../../providers/task_provider.dart';
import '../../providers/settings_provider.dart';
import 'package:intl/intl.dart';
import 'widgets/clock_header.dart';
import 'widgets/task_card.dart';

/// Main home screen showing today's tasks.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Future<void> _reorder(int oldIndex, int newIndex, List<Task> tasks) async {
    if (newIndex > oldIndex) newIndex--;
    final reordered = List<Task>.from(tasks);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);
    // Disable SmartSort when user manually reorders
    ref.read(settingsProvider.notifier).setSmartSortEnabled(false);
    await ref.read(taskMutationProvider.notifier).updateSortOrders(reordered);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;
    final taskAsync = ref.watch(taskListProvider);
    final labelsAsync = ref.watch(labelsProvider);
    final settings = ref.watch(settingsProvider);
    final selectedDate = ref.watch(selectedDateProvider);

    final labels = {
      for (final l in labelsAsync.asData?.value ?? <Label>[]) l.id: l
    };

    final now = DateTime.now();
    final isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;
    final heading =
        isToday ? 'Today' : DateFormat('MMM d, yyyy').format(selectedDate);

    return SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(heading,
                    style: TextStyle(
                        color: tokens.textPrimary,
                        fontSize: 24,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const ClockHeader(),
          // Task list
          Expanded(
            child: taskAsync.when(
              data: (tasks) {
                if (tasks.isEmpty) {
                  return _buildEmptyState(context, tokens);
                }
                return _buildTaskList(context, tasks, labels, tokens, settings);
              },
              loading: () => Center(
                child: CircularProgressIndicator(
                  color: tokens.textPrimary,
                  strokeWidth: 2,
                ),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load tasks. Pull to refresh.',
                    style: TextStyle(color: tokens.errorTextColor),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(
    BuildContext context,
    List<Task> tasks,
    Map<int, Label> labels,
    AppColorTokens tokens,
    AppSettings settings,
  ) {
    final animate =
        settings.animationsEnabled && !MediaQuery.of(context).disableAnimations;

    return Scrollbar(
      thumbVisibility: true,
      child: ReorderableListView.builder(
        itemCount: tasks.length,
        padding: const EdgeInsets.only(bottom: 80),
        onReorder: (oldIndex, newIndex) => _reorder(oldIndex, newIndex, tasks),
        proxyDecorator: (child, index, animation) => AnimatedBuilder(
          animation: animation,
          builder: (_, __) => Material(
            elevation: 0,
            color: Colors.transparent,
            child: child,
          ),
        ),
        buildDefaultDragHandles: false,
        itemBuilder: (ctx, index) {
          final task = tasks[index];
          final label = task.labelId != null ? labels[task.labelId] : null;

          Widget card = TaskCard(
            key: ValueKey(task.id),
            task: task,
            label: label,
            onEdit: () => _openEditForm(task),
          );

          // Wrap with drag handler so long pressing anywhere drags it
          card = ReorderableDelayedDragStartListener(
            key: ValueKey('row-${task.id}'),
            index: index,
            child: card,
          );

          if (animate) {
            return AnimatedSlide(
              key: ValueKey('anim-${task.id}'),
              offset: Offset.zero,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              child: card,
            );
          }
          return card;
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppColorTokens tokens) {
    final now = DateTime.now();
    final isWeekend = now.weekday >= 6;
    final message = isWeekend
        ? 'All done! Enjoy your rest day. 🌿'
        : 'No tasks for today. Tap + to create one.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: neuDecoration(
                  tokens: tokens, style: NeuStyle.inset, radius: 40),
              child: const Center(
                  child: Text('✓', style: TextStyle(fontSize: 32))),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              style: TextStyle(
                color: tokens.textMuted,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _openEditForm(Task task) {
    Navigator.of(context).pushNamed('/task-form', arguments: task);
  }
}
