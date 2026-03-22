// UI_SPEC.md — RepeatSelector: 4 pills (Once / Daily / Weekdays / Custom).
// Custom reveals 7 weekday toggles (M T W T F S S).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/neu_decoration.dart';

class RepeatSelector extends StatelessWidget {
  final int value; // 0=once,1=daily,2=weekdays,3=custom
  final List<int> customDays; // 0=Mon, 6=Sun
  final String? errorText;
  final ValueChanged<int> onRepeatChanged;
  final ValueChanged<List<int>> onCustomDaysChanged;

  const RepeatSelector({
    super.key,
    required this.value,
    required this.customDays,
    this.errorText,
    required this.onRepeatChanged,
    required this.onCustomDaysChanged,
  });

  static const _repeatLabels = ['Once', 'Daily', 'Weekdays', 'Custom'];
  static const _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _daySemantics = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 repeat pills
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(4, (i) {
            final isSelected = value == i;
            return Semantics(
              label: _repeatLabels[i],
              selected: isSelected,
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onRepeatChanged(i);
                },
                child: Container(
                  constraints:
                      const BoxConstraints(minWidth: 72, minHeight: 48),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: neuDecoration(
                    tokens: tokens,
                    style: isSelected ? NeuStyle.inset : NeuStyle.raised,
                    radius: 20,
                  ),
                  child: Text(
                    _repeatLabels[i],
                    style: TextStyle(
                      color: tokens.textPrimary,
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        // Custom day selector
        if (value == 3) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(7, (i) {
              final isActive = customDays.contains(i);
              return Semantics(
                label: _daySemantics[i],
                selected: isActive,
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    final newDays = List<int>.from(customDays);
                    if (isActive) {
                      newDays.remove(i);
                    } else {
                      newDays.add(i);
                      newDays.sort();
                    }
                    onCustomDaysChanged(newDays);
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: neuDecoration(
                      tokens: tokens,
                      style: isActive ? NeuStyle.inset : NeuStyle.raised,
                      radius: 20,
                    ),
                    child: Center(
                      child: Text(
                        _dayLabels[i],
                        style: TextStyle(
                          color: tokens.textPrimary,
                          fontSize: 13,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
          if (errorText != null) ...[
            const SizedBox(height: 6),
            Text(
              errorText!,
              style: TextStyle(color: tokens.errorTextColor, fontSize: 12),
            ),
          ],
        ],
      ],
    );
  }
}
