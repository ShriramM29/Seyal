// UI_SPEC.md — LabelPicker widget.
// Dropdown of existing labels sorted by usageCount + "New Label" option.
// New label: inline NeuInput + 5-circle opacity selector.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/neu_decoration.dart';
import '../../../core/database/isar_service.dart';
import '../../../models/label.dart';
import '../../../providers/task_provider.dart';
import '../../../shared/neu_card.dart';
import '../../../shared/neu_input.dart';
import '../../../shared/neu_button.dart';

/// Label picker with "New Label" inline creation.
class LabelPicker extends ConsumerStatefulWidget {
  final Label? selected;
  final ValueChanged<Label?> onSelected;

  const LabelPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  ConsumerState<LabelPicker> createState() => _LabelPickerState();
}

class _LabelPickerState extends ConsumerState<LabelPicker> {
  bool _creatingNew = false;
  final _nameCtrl = TextEditingController();
  int _newOpacityTier = 3;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  AppColorTokens get _tokens => Theme.of(context).extension<AppColorTokens>()!;

  Future<void> _createLabel() async {
    if (_nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Label name is required');
      return;
    }
    if (_nameCtrl.text.trim().length > 30) {
      setState(() => _error = 'Label name is too long (max 30 chars)');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final db = ref.read(isarServiceProvider);
      final label = Label.create(
        name: _nameCtrl.text.trim(),
        opacityTier: _newOpacityTier,
      );
      final saved = await db.saveLabel(label);
      ref.invalidate(labelsProvider);
      widget.onSelected(saved);
      setState(() {
        _creatingNew = false;
        _saving = false;
        _nameCtrl.clear();
        _newOpacityTier = 3;
      });
    } on IsarDuplicateException catch (_) {
      setState(() {
        _error = 'A label with this name already exists';
        _saving = false;
      });
    } on IsarWriteException catch (_) {
      setState(() {
        _error = 'Could not create label. Try again.';
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens;
    final labelsAsync = ref.watch(labelsProvider);
    final labels = labelsAsync.asData?.value ?? <Label>[];

    if (_creatingNew) {
      return _buildNewLabelForm(tokens);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Selected label chip or "No label" tap target
        NeuCard(
          style: widget.selected != null ? NeuStyle.inset : NeuStyle.raised,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          onTap: () => _showPicker(context, labels, tokens),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.selected?.name ?? 'No label',
                  style: TextStyle(
                    color: widget.selected != null
                        ? tokens.textPrimary
                        : tokens.textMuted,
                    fontSize: 15,
                  ),
                ),
              ),
              Icon(Icons.expand_more, color: tokens.textMuted, size: 20),
            ],
          ),
        ),
        if (widget.selected != null) ...[
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => widget.onSelected(null),
            child: Text(
              'Remove label',
              style: TextStyle(color: tokens.textMuted, fontSize: 12),
            ),
          ),
        ],
      ],
    );
  }

  void _showPicker(
      BuildContext context, List<Label> labels, AppColorTokens tokens) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: tokens.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ...labels.map((l) => ListTile(
                  title:
                      Text(l.name, style: TextStyle(color: tokens.textPrimary)),
                  trailing: widget.selected?.id == l.id
                      ? Icon(Icons.check, color: tokens.textPrimary)
                      : null,
                  onTap: () {
                    widget.onSelected(l);
                    Navigator.of(context).pop();
                  },
                )),
            const Divider(),
            ListTile(
              leading: Icon(Icons.add, color: tokens.textPrimary),
              title: Text('New Label',
                  style: TextStyle(color: tokens.textPrimary)),
              onTap: () {
                Navigator.of(context).pop();
                setState(() => _creatingNew = true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewLabelForm(AppColorTokens tokens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NeuInput(
          label: 'New Label Name',
          hintText: 'e.g. Work, Health, Personal',
          controller: _nameCtrl,
          errorText: _error,
          maxLength: 30,
        ),
        const SizedBox(height: 12),
        // Opacity tier selector (5 circles)
        Text('Visibility',
            style: TextStyle(color: tokens.textMuted, fontSize: 12)),
        const SizedBox(height: 6),
        Row(
          children: List.generate(5, (i) {
            final tier = i + 1;
            final isSelected = _newOpacityTier == tier;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => setState(() => _newOpacityTier = tier),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: neuDecoration(
                    tokens: tokens,
                    style: isSelected ? NeuStyle.inset : NeuStyle.raised,
                    radius: 16,
                  ),
                  child: Center(
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tokens.textPrimary.withAlpha(
                          (0.2 * tier * 255).round(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: NeuButton(
                label: 'Cancel',
                onTap: () => setState(() {
                  _creatingNew = false;
                  _error = null;
                  _nameCtrl.clear();
                }),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NeuButton(
                label: 'Create',
                onTap: _createLabel,
                loading: _saving,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
