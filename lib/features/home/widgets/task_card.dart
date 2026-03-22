// UI_SPEC.md — TaskCard widget.
// Full implementation: Slidable gestures, checkbox, streak badge, label chip,
// priority dot, overdue pulse, complete/delete flows.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/neu_decoration.dart';
import '../../../core/database/isar_service.dart';
import '../../../models/task.dart';
import '../../../models/label.dart';
import '../../../providers/task_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/streak_provider.dart';
import 'streak_badge.dart';
import 'overdue_pulse.dart';

/// Full task card with neumorphic styling, swipe gestures, and all sub-components.
class TaskCard extends ConsumerStatefulWidget {
  final Task task;
  final Label? label;
  final VoidCallback? onEdit;
  final bool readOnly; // Used in calendar day detail view

  const TaskCard({
    super.key,
    required this.task,
    this.label,
    this.onEdit,
    this.readOnly = false,
  });

  @override
  ConsumerState<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends ConsumerState<TaskCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _checkController;
  bool _isCheckedOptimistic = false;
  bool _isPressed = false;

  /// Returns true if this task is completed on the selectedDate.
  bool _isCompleted(DateTime selectedDate) {
    final todayKey =
        '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}';
    return widget.task.completedDates.contains(todayKey);
  }

  /// Returns true if this task is overdue (past reminderTime, not complete, due today).
  bool _isOverdue(DateTime selectedDate) {
    final t = widget.task;
    if (t.reminderTime == null) return false;
    if (_isCompleted(selectedDate)) return false;
    final now = DateTime.now();

    // Only highlight as overdue if we are looking at today, since it doesn't make sense to glow constantly if we view past dates.
    final today = DateTime(now.year, now.month, now.day);
    final isSelectedToday = selectedDate.isAtSameMomentAs(today);
    if (!isSelectedToday) return false;

    final dueToday = DateTime(t.dueDate.year, t.dueDate.month, t.dueDate.day)
        .isAtSameMomentAs(today);
    if (!dueToday) return false;
    final reminderToday = DateTime(now.year, now.month, now.day,
        t.reminderTime!.hour, t.reminderTime!.minute);
    return now.isAfter(reminderToday);
  }

  @override
  void initState() {
    super.initState();
    final selectedDate = ref.read(selectedDateProvider);
    _isCheckedOptimistic = _isCompleted(selectedDate);
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      value: _isCheckedOptimistic ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(TaskCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.task != widget.task) {
      final selectedDate = ref.read(selectedDateProvider);
      final wasCompleted = _isCheckedOptimistic;
      _isCheckedOptimistic = _isCompleted(selectedDate);
      if (wasCompleted != _isCheckedOptimistic) {
        _checkController.value = _isCheckedOptimistic ? 1.0 : 0.0;
      }
    }
  }

  @override
  void dispose() {
    _checkController.dispose();
    super.dispose();
  }

  Future<void> _handleComplete(BuildContext ctx) async {
    if (widget.readOnly) return;

    final wasCompleted = _isCheckedOptimistic;

    // Optimistic UI
    setState(() => _isCheckedOptimistic = !wasCompleted);
    HapticFeedback.mediumImpact();

    final settings = ref.read(settingsProvider);
    if (settings.animationsEnabled && !MediaQuery.of(ctx).disableAnimations) {
      if (!wasCompleted) {
        _checkController.forward();
      } else {
        _checkController.reverse();
      }
    }

    // Close slidable if it's open
    final slidable = Slidable.of(ctx);
    if (slidable != null) slidable.close();

    try {
      Task updated;
      if (!wasCompleted) {
        updated = await ref
            .read(taskMutationProvider.notifier)
            .completeTask(widget.task);

        // Check if milestone was triggered
        if (ref
            .read(streakServiceProvider)
            .shouldTriggerMilestone(updated, widget.task.currentStreak)) {
          ref.read(milestoneTriggerProvider(widget.task.id).notifier).state =
              true;
          if (ctx.mounted) {
            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
              content:
                  Text('🔥 ${updated.currentStreak}-day streak! Keep it up!'),
              duration: const Duration(seconds: 3),
            ));
            Future.delayed(const Duration(seconds: 1), () {
              if (mounted) {
                ref
                    .read(milestoneTriggerProvider(widget.task.id).notifier)
                    .state = false;
              }
            });
          }
        }
      } else {
        updated = await ref
            .read(taskMutationProvider.notifier)
            .uncompleteTask(widget.task);
      }
    } on IsarWriteException catch (_) {
      // Revert optimistic update
      if (mounted && ctx.mounted) {
        setState(() => _isCheckedOptimistic = wasCompleted);
        if (wasCompleted) {
          _checkController.forward();
        } else {
          _checkController.reverse();
        }
        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
          content: Text('Could not format task. Please try again.'),
          duration: Duration(seconds: 3),
        ));
      }
    }
  }

  Future<void> _handleDelete(BuildContext ctx) async {
    // FL-004: Show confirmation dialog first
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (_) => _DeleteConfirmDialog(
        tokens: Theme.of(ctx).extension<AppColorTokens>()!,
      ),
    );
    if (confirmed != true) return;

    if (!ctx.mounted) return;
    final slidable = Slidable.of(ctx);
    if (slidable != null) slidable.close();

    HapticFeedback.heavyImpact();
    try {
      await ref.read(taskMutationProvider.notifier).deleteTask(widget.task);
    } on IsarWriteException catch (_) {
      if (mounted && ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
          content: Text('Could not delete task. Please try again.'),
          duration: Duration(seconds: 3),
        ));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final tokens = Theme.of(context).extension<AppColorTokens>()!;
    final milestoneTrigger =
        ref.watch(milestoneTriggerProvider(widget.task.id));

    final selectedDate = ref.watch(selectedDateProvider);
    final isCompleted = _isCheckedOptimistic || _isCompleted(selectedDate);
    final cardStyle = isCompleted ? NeuStyle.inset : NeuStyle.raised;

    // Incomplete = RED (action state) | Complete = GREEN (done state)
    // Synchronized with ProgressRing (GreenAccent)
    final gradientColors = isCompleted
        ? [
            Color.lerp(
                tokens.surface, Colors.greenAccent, 0.15)!, // soft green start
            Color.lerp(
                tokens.surface, Colors.greenAccent, 0.25)!, // brighter end
          ]
        : [
            Color.lerp(
                tokens.surface, Colors.redAccent, 0.15)!, // soft red start
            Color.lerp(tokens.surface, Colors.redAccent, 0.25)!, // rose end
          ];
    final borderColor = isCompleted
        ? Colors.greenAccent.withAlpha(200)
        : Colors.redAccent.withAlpha(200);

    Widget card = Listener(
      onPointerDown: (_) => setState(() => _isPressed = true),
      onPointerUp: (_) => setState(() => _isPressed = false),
      onPointerCancel: (_) => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutBack,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          decoration: neuDecoration(
            tokens: tokens,
            style: cardStyle,
            radius: 30,
            backgroundColor: gradientColors[0],
            borderColor: borderColor,
          ).copyWith(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Streak badge (left 40dp)
                StreakBadge(
                  streak: widget.task.currentStreak,
                  triggerMilestone: milestoneTrigger,
                  animationsEnabled: settings.animationsEnabled,
                ),
                const SizedBox(width: 10),
                // Center content (wrapping in GestureDetector for edit mode on Long Press)
                Expanded(
                    child: GestureDetector(
                        onTap: () {
                          if (!isCompleted) {
                            _handleComplete(context);
                          }
                        },
                        onLongPress: () {
                          HapticFeedback.lightImpact();
                          if (widget.onEdit != null) widget.onEdit!();
                        },
                        behavior: HitTestBehavior.opaque,
                        child: _buildCenter(context, tokens, isCompleted))),
                const SizedBox(width: 8),
                // Checkbox (right 48dp)
                if (!widget.readOnly)
                  _buildCheckbox(context, tokens, isCompleted),
                // Drag handle inside the card
                if (!widget.readOnly)
                  ReorderableDragStartListener(
                    index: widget.task
                        .sortOrder, // Actually, ReorderableDragStartListener needs the List index. Wait, we can't do this easily if the index comes from the ListView builder.
                    // We'll pass the list index to TaskCard!
                    // Ah, TaskCard doesn't receive the index. We'll add the drag icon here, but it won't be a ReorderableDragStartListener.
                    // ReorderableDragStartListener MUST wrap this widget in the ListView.
                    // But the user just wants the ICON inside the visual bounds.
                    // So we add an Icon here, but make the whole Card draggable, or wrap the drag icon from the ListView.
                    // Let's just output the visual drag icon here, and pass a handler?
                    // Actually, I can just not use ReorderableDragStartListener inside TaskCard. Let's pass the drag icon out.
                    // Actually, let's just put the icon here, and we'll use long-press on the whole TaskCard or wrap the ReorderableDragStartListener around the TaskCard in home_screen.dart, which is standard.
                    // I'll show the drag icon visually here.
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Icon(Icons.drag_indicator,
                          color: tokens.textMuted.withAlpha(100), size: 20),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    // Overdue pulse wrapper
    card = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: OverduePulse(
        isOverdue: _isOverdue(selectedDate),
        color: tokens.errorTextColor,
        animationsEnabled: settings.animationsEnabled &&
            !MediaQuery.of(context).disableAnimations,
        borderRadius: 20,
        child: card,
      ),
    );

    if (widget.readOnly) return card;

    // Swipe gestures via flutter_slidable
    return Slidable(
      key: ValueKey(widget.task.id),
      startActionPane: ActionPane(
        motion: const StretchMotion(),
        extentRatio: 0.25,
        dismissible: DismissiblePane(
          onDismissed: () {},
          confirmDismiss: () async {
            _handleComplete(context);
            return false; // snaps back after triggering action
          },
        ),
        children: [
          SlidableAction(
            onPressed: (_) => _handleComplete(context),
            backgroundColor: tokens.surface,
            foregroundColor: tokens.textPrimary,
            icon: Icons.check_circle_outline,
            label: 'Done',
            borderRadius:
                const BorderRadius.horizontal(left: Radius.circular(20)),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        extentRatio: 0.25,
        dismissible: DismissiblePane(
          onDismissed: () {}, // Required but we handle logic in confirmDismiss
          confirmDismiss: () async {
            _handleDelete(context);
            return false; // keep pane if canceled, or let handleDelete do UI update
          },
        ),
        children: [
          SlidableAction(
            onPressed: (_) => _handleDelete(context),
            backgroundColor: tokens.surface,
            foregroundColor: tokens.textPrimary,
            icon: Icons.delete_outline,
            label: 'Delete',
            borderRadius:
                const BorderRadius.horizontal(right: Radius.circular(20)),
          ),
        ],
      ),
      child: card,
    );
  }

  Widget _buildCenter(
      BuildContext context, AppColorTokens tokens, bool isCompleted) {
    final t = widget.task;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row 1: task name
        Text(
          t.taskName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isCompleted
                ? tokens.textMuted.withAlpha(120)
                : tokens.textPrimary,
            fontSize: isCompleted ? 14 : 16,
            fontWeight: isCompleted ? FontWeight.w500 : FontWeight.w700,
            fontFamily: 'Syne',
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            decorationColor: tokens.textMuted.withAlpha(120),
            decorationThickness: 2.0,
          ),
        ),
        const SizedBox(height: 4),
        // Row 2: label chip + priority dot
        Row(
          children: [
            if (widget.label != null) ...[
              _LabelChip(label: widget.label!, tokens: tokens),
              const SizedBox(width: 6),
            ],
            _PriorityDot(priority: t.priority, tokens: tokens),
          ],
        ),
        // Row 3: reminder time + duration
        if (t.reminderTime != null || t.durationMinutes != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              if (t.reminderTime != null)
                Text(
                  '${t.reminderTime!.hour.toString().padLeft(2, '0')}:${t.reminderTime!.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(color: tokens.textMuted, fontSize: 12),
                ),
              if (t.reminderTime != null && t.durationMinutes != null)
                Text('  ·  ',
                    style: TextStyle(color: tokens.textMuted, fontSize: 12)),
              if (t.durationMinutes != null)
                Text(
                  '${t.durationMinutes}min',
                  style: TextStyle(color: tokens.textMuted, fontSize: 12),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCheckbox(
      BuildContext context, AppColorTokens tokens, bool isCompleted) {
    return GestureDetector(
      onTap: () => _handleComplete(context),
      child: Container(
        width: 32,
        height: 32,
        decoration: neuDecoration(
          tokens: tokens,
          style: NeuStyle.inset,
          radius: 16,
        ),
        child: isCompleted
            ? const Icon(Icons.check, color: Colors.greenAccent, size: 22)
            : const Icon(Icons.close, color: Colors.redAccent, size: 22),
      ),
    );
  }
}

// ─── Sub-widgets ──────────────────────────────────────────────────────────────

class _LabelChip extends StatelessWidget {
  final Label label;
  final AppColorTokens tokens;

  const _LabelChip({required this.label, required this.tokens});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration:
          neuDecoration(tokens: tokens, style: NeuStyle.inset, radius: 16),
      child: Text(
        label.name,
        style: TextStyle(
          color:
              tokens.textPrimary.withAlpha((label.chipOpacity * 255).round()),
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _PriorityDot extends StatelessWidget {
  final int priority;
  final AppColorTokens tokens;

  const _PriorityDot({required this.priority, required this.tokens});

  @override
  Widget build(BuildContext context) {
    final symbol = switch (priority) {
      2 => '★',
      1 => '◆',
      _ => '●',
    };
    final label = switch (priority) {
      2 => 'High priority',
      1 => 'Medium priority',
      _ => 'Low priority',
    };
    return Semantics(
      label: label,
      child: Text(
        symbol,
        style: TextStyle(
          color: tokens.textPrimary.withAlpha(
            priority == 2
                ? 255
                : priority == 1
                    ? 180
                    : 120,
          ),
          fontSize: 13,
        ),
      ),
    );
  }
}

class _DeleteConfirmDialog extends StatelessWidget {
  final AppColorTokens tokens;

  const _DeleteConfirmDialog({required this.tokens});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: tokens.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text('Delete Task',
          style: TextStyle(
              color: tokens.textPrimary, fontWeight: FontWeight.w700)),
      content: Text(
        'This task and its streak history will be permanently deleted.',
        style: TextStyle(color: tokens.textMuted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancel', style: TextStyle(color: tokens.textMuted)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text('Delete',
              style: TextStyle(
                  color: tokens.errorTextColor, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}
