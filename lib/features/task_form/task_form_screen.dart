// FL-002 — Task Form Screen. Full validation, label picker, priority,
// repeat selector, reminder time. Discard confirmation if dirty.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neu_decoration.dart';
import '../../core/database/isar_service.dart';
import '../../core/notifications/notification_service.dart';
import '../../models/task.dart';
import '../../models/label.dart';
import '../../providers/task_provider.dart';
import '../../shared/neu_card.dart';
import '../../shared/neu_button.dart';
import '../../shared/neu_input.dart';
import 'widgets/label_picker.dart';
import 'widgets/priority_toggle.dart';
import 'widgets/repeat_selector.dart';

/// Create or edit a task.
class TaskFormScreen extends ConsumerStatefulWidget {
  /// If non-null, editing existing task. Otherwise creating new.
  final dynamic task; // Task? — dynamic to allow null from route args

  const TaskFormScreen({super.key, this.task});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _notesCtrl;
  late TextEditingController _durationCtrl;

  int _priority = 1; // 0=low, 1=med, 2=high
  int _repeat = 0;
  List<int> _customDays = [];
  Label? _selectedLabel;
  DateTime? _reminderTime;
  DateTime _dueDate = DateTime.now();

  bool _saving = false;
  bool _isDirty = false;

  // Validation error texts
  String? _nameError;
  String? _repeatError;

  Task? get _existingTask => widget.task is Task ? widget.task as Task : null;

  @override
  void initState() {
    super.initState();
    final t = _existingTask;
    _nameCtrl = TextEditingController(text: t?.taskName ?? '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _durationCtrl =
        TextEditingController(text: t?.durationMinutes?.toString() ?? '');
    if (t != null) {
      _priority = t.priority;
      _repeat = t.repeat;
      _customDays = List.from(t.customDays);
      _reminderTime = t.reminderTime;
      _dueDate = t.dueDate;
    }

    _nameCtrl.addListener(_markDirty);
    _notesCtrl.addListener(_markDirty);
    _durationCtrl.addListener(_markDirty);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    _durationCtrl.dispose();
    super.dispose();
  }

  void _markDirty() => setState(() => _isDirty = true);

  AppColorTokens get _tokens => Theme.of(context).extension<AppColorTokens>()!;

  bool _validate() {
    setState(() {
      _nameError = null;
      _repeatError = null;
    });

    bool valid = true;

    // ERR-001: Task name required
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _nameError = 'Task name is required');
      valid = false;
    } else if (_nameCtrl.text.trim().length > 80) {
      // ERR-002: Name too long
      setState(() => _nameError = 'Task name is too long (max 80 chars)');
      valid = false;
    }

    // ERR-003: Custom repeat with no days
    if (_repeat == 3 && _customDays.isEmpty) {
      setState(
          () => _repeatError = 'Select at least one day for custom repeat');
      valid = false;
    }

    return valid;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    if (_saving) return;

    setState(() => _saving = true);
    HapticFeedback.lightImpact();

    try {
      // Refresh labels to get latest ids
      final labelsData = await ref.read(labelsProvider.future);
      final labelByName = {for (final l in labelsData) l.name: l};

      int? labelId;
      if (_selectedLabel != null) {
        labelId = labelByName[_selectedLabel!.name]?.id ?? _selectedLabel!.id;
      } else if (_existingTask?.labelId != null) {
        labelId = _existingTask!.labelId;
      }

      int? durationMin;
      if (_durationCtrl.text.isNotEmpty) {
        durationMin = int.tryParse(_durationCtrl.text.trim());
        // ERR-004: Duration out of range
        if (durationMin == null || durationMin < 1 || durationMin > 480) {
          setState(() {
            _saving = false;
            _nameError = null;
          });
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Duration must be between 1 and 480 minutes'),
            duration: Duration(seconds: 3),
          ));
          return;
        }
      }

      final task = _existingTask != null
          ? _existingTask!.copyWith(
              taskName: _nameCtrl.text.trim(),
              notes: _notesCtrl.text.trim().isEmpty
                  ? null
                  : _notesCtrl.text.trim(),
              durationMinutes: durationMin,
              labelId: labelId,
              clearLabelId: labelId == null,
              priority: _priority,
              reminderTime: _reminderTime,
              clearReminderTime: _reminderTime == null,
              dueDate: _dueDate,
              repeat: _repeat,
              customDays: _customDays,
            )
          : Task.create(
              taskName: _nameCtrl.text.trim(),
              notes: _notesCtrl.text.trim().isEmpty
                  ? null
                  : _notesCtrl.text.trim(),
              durationMinutes: durationMin,
              labelId: labelId,
              priority: _priority,
              reminderTime: _reminderTime,
              dueDate: _dueDate,
              repeat: _repeat,
              customDays: _customDays,
              sortOrder: 0,
            );

      await ref.read(taskMutationProvider.notifier).saveTask(
            task,
            scheduleNotification: _reminderTime != null,
          );

      if (mounted) Navigator.of(context).pop();
    } on IsarWriteException catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not save task. Please try again.'),
          duration: Duration(seconds: 3),
        ));
        setState(() => _saving = false);
      }
    } on NotificationScheduleException catch (_) {
      // ERR-011: notification failed — save still succeeds
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Task saved, but reminder could not be scheduled. Check notification permissions.'),
          duration: Duration(seconds: 4),
        ));
        Navigator.of(context).pop();
      }
    }
  }

  Future<bool> _onWillPop() async {
    if (!_isDirty) return true;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _tokens.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Discard changes?',
            style: TextStyle(
                color: _tokens.textPrimary, fontWeight: FontWeight.w700)),
        content: Text('Your changes will not be saved.',
            style: TextStyle(color: _tokens.textMuted)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Keep editing',
                  style: TextStyle(color: _tokens.textMuted))),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Discard',
                  style: TextStyle(
                      color: _tokens.errorTextColor,
                      fontWeight: FontWeight.w700))),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _pickReminderTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime != null
          ? TimeOfDay(hour: _reminderTime!.hour, minute: _reminderTime!.minute)
          : now,
    );
    if (picked != null) {
      setState(() {
        _isDirty = true;
        _reminderTime = DateTime(
          _dueDate.year,
          _dueDate.month,
          _dueDate.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens;

    return PopScope(
      canPop: !_isDirty,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _onWillPop();
          if (shouldPop && context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: tokens.background,
        appBar: AppBar(
          title: Text(
            _existingTask != null ? 'Edit Task' : 'New Task',
            style: TextStyle(
                color: tokens.textPrimary, fontWeight: FontWeight.w700),
          ),
          backgroundColor: tokens.background,
          foregroundColor: tokens.textPrimary,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close, color: tokens.textPrimary),
            onPressed: () async {
              if (await _onWillPop() && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Task Name
                NeuInput(
                  label: 'Task Name *',
                  hintText: 'What do you need to do?',
                  controller: _nameCtrl,
                  errorText: _nameError,
                  maxLength: 80,
                ),
                const SizedBox(height: 16),

                // Notes
                NeuInput(
                  label: 'Notes (optional)',
                  hintText: 'Additional details...',
                  controller: _notesCtrl,
                  multiline: true,
                  maxLines: 4,
                ),
                const SizedBox(height: 16),

                // Duration
                NeuInput(
                  label: 'Duration (minutes)',
                  hintText: 'e.g. 30',
                  controller: _durationCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const SizedBox(height: 20),

                // Priority toggle
                _SectionLabel('Priority', tokens),
                const SizedBox(height: 8),
                PriorityToggle(
                  value: _priority,
                  onChanged: (v) => setState(() {
                    _priority = v;
                    _isDirty = true;
                  }),
                ),
                const SizedBox(height: 20),

                // Repeat selector
                _SectionLabel('Repeat', tokens),
                const SizedBox(height: 8),
                RepeatSelector(
                  value: _repeat,
                  customDays: _customDays,
                  errorText: _repeatError,
                  onRepeatChanged: (v) => setState(() {
                    _repeat = v;
                    _isDirty = true;
                    if (v != 3) _customDays = [];
                    _repeatError = null;
                  }),
                  onCustomDaysChanged: (days) => setState(() {
                    _customDays = days;
                    _isDirty = true;
                    if (days.isNotEmpty) _repeatError = null;
                  }),
                ),
                const SizedBox(height: 20),

                // Reminder time
                _SectionLabel('Reminder', tokens),
                const SizedBox(height: 8),
                _buildReminderPicker(tokens),
                const SizedBox(height: 20),

                // Label picker
                _SectionLabel('Label', tokens),
                const SizedBox(height: 8),
                LabelPicker(
                  selected: _selectedLabel,
                  onSelected: (label) => setState(() {
                    _selectedLabel = label;
                    _isDirty = true;
                  }),
                ),
                const SizedBox(height: 32),

                // Save button
                NeuButton(
                  label: _existingTask != null ? 'Save Changes' : 'Create Task',
                  onTap: _save,
                  loading: _saving,
                  minWidth: double.infinity,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReminderPicker(AppColorTokens tokens) {
    final timeStr = _reminderTime != null
        ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
        : 'No reminder';

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _pickReminderTime,
            child: NeuCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Text(
                timeStr,
                style: TextStyle(
                  color: _reminderTime != null
                      ? tokens.textPrimary
                      : tokens.textMuted,
                  fontSize: 15,
                ),
              ),
            ),
          ),
        ),
        if (_reminderTime != null) ...[
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => setState(() {
              _reminderTime = null;
              _isDirty = true;
            }),
            child: Container(
              width: 40,
              height: 40,
              decoration: neuDecoration(
                  tokens: tokens, style: NeuStyle.raised, radius: 20),
              child: Icon(Icons.close, color: tokens.textMuted, size: 18),
            ),
          ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  final AppColorTokens tokens;
  const _SectionLabel(this.text, this.tokens);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: tokens.textMuted,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
