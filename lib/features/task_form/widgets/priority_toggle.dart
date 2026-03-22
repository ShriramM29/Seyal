// UI_SPEC.md — PriorityToggle: 3 NeuCard pills (Low / Med / High).
// Selected = inset, unselected = raised. Priority symbols: ● ◆ ★.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/neu_decoration.dart';

class PriorityToggle extends StatelessWidget {
  final int value; // 0=low, 1=med, 2=high
  final ValueChanged<int> onChanged;

  const PriorityToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;

    return Row(
      children: [
        _PriorityPill(
          symbol: '●',
          label: 'Low',
          semanticLabel: 'Low priority',
          priority: 0,
          selected: value == 0,
          tokens: tokens,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(0);
          },
        ),
        const SizedBox(width: 8),
        _PriorityPill(
          symbol: '◆',
          label: 'Med',
          semanticLabel: 'Medium priority',
          priority: 1,
          selected: value == 1,
          tokens: tokens,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(1);
          },
        ),
        const SizedBox(width: 8),
        _PriorityPill(
          symbol: '★',
          label: 'High',
          semanticLabel: 'High priority',
          priority: 2,
          selected: value == 2,
          tokens: tokens,
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(2);
          },
        ),
      ],
    );
  }
}

class _PriorityPill extends StatelessWidget {
  final String symbol;
  final String label;
  final String semanticLabel;
  final int priority;
  final bool selected;
  final AppColorTokens tokens;
  final VoidCallback onTap;

  const _PriorityPill({
    required this.symbol,
    required this.label,
    required this.semanticLabel,
    required this.priority,
    required this.selected,
    required this.tokens,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minWidth: 72, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: neuDecoration(
            tokens: tokens,
            style: selected ? NeuStyle.inset : NeuStyle.raised,
            radius: 20,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                symbol,
                style: TextStyle(
                  color: tokens.textPrimary.withAlpha(
                    priority == 2
                        ? 255
                        : priority == 1
                            ? 180
                            : 120,
                  ),
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: tokens.textPrimary,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
