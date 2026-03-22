// UI_SPEC.md Section 6 â€” NeuToggle: on/off switch with raisedâ†’inset transition.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/neu_decoration.dart';

/// A neumorphic on/off toggle. Semantics included.
/// Minimum touch target: 48Ã—48dp.
class NeuToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;
  final Widget? activeChild;
  final Widget? inactiveChild;

  const NeuToggle({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.activeChild,
    this.inactiveChild,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = _tokensFromContext(context);

    return Semantics(
      label: semanticLabel,
      checked: value,
      child: GestureDetector(
        onTap: onChanged != null
            ? () {
                HapticFeedback.lightImpact();
                onChanged!(!value);
              }
            : null,
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          decoration: neuDecoration(
            tokens: tokens,
            style: value ? NeuStyle.inset : NeuStyle.raised,
            radius: 20,
          ),
          child: Center(
            child: value
                ? (activeChild ??
                    Icon(Icons.check, color: tokens.textPrimary, size: 20))
                : (inactiveChild ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }

  static AppColorTokens _tokensFromContext(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>()!;
  }
}

/// Segmented pill toggle (e.g., Low | Med | High, Once | Daily | ...).
/// Shows multiple options; tapping one selects it (inset) and others raise.
class NeuSegmentedToggle<T> extends StatelessWidget {
  final List<T> values;
  final List<String> labels;
  final T selectedValue;
  final ValueChanged<T> onChanged;
  final double radius;
  final EdgeInsetsGeometry itemPadding;

  const NeuSegmentedToggle({
    super.key,
    required this.values,
    required this.labels,
    required this.selectedValue,
    required this.onChanged,
    this.radius = 20.0,
    this.itemPadding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  }) : assert(values.length == labels.length);

  @override
  Widget build(BuildContext context) {
    final tokens = _tokensFromContext(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(values.length, (i) {
        final isSelected = values[i] == selectedValue;
        return Padding(
          padding: EdgeInsets.only(right: i < values.length - 1 ? 8 : 0),
          child: Semantics(
            label: labels[i],
            selected: isSelected,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(values[i]);
              },
              child: Container(
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                padding: itemPadding,
                decoration: neuDecoration(
                  tokens: tokens,
                  style: isSelected ? NeuStyle.inset : NeuStyle.raised,
                  radius: radius,
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    color: tokens.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  static AppColorTokens _tokensFromContext(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>()!;
  }
}
