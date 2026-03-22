// UI_SPEC.md — DayDot: CustomPainter with 5 visual completion states.
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum DayDotState {
  none, // No tasks
  partial, // Some tasks completed
  allComplete, // All tasks completed
  missed, // Tasks were scheduled but none completed (past day)
  lateComplete, // Completed after scheduled time
}

class DayDot extends StatelessWidget {
  final int completedCount;
  final DayDotState state;
  final AppColorTokens tokens;

  const DayDot({
    super.key,
    required this.completedCount,
    required this.state,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    if (state == DayDotState.none) return const SizedBox.shrink();

    final color = switch (state) {
      DayDotState.allComplete => tokens.textPrimary,
      DayDotState.partial => tokens.textPrimary.withAlpha(153),
      DayDotState.missed => tokens.errorTextColor.withAlpha(153),
      DayDotState.lateComplete => tokens.textMuted,
      DayDotState.none => Colors.transparent,
    };

    return Semantics(
      label: switch (state) {
        DayDotState.allComplete => 'All tasks completed',
        DayDotState.partial =>
          '$completedCount task${completedCount == 1 ? '' : 's'} completed',
        DayDotState.missed => 'Missed tasks',
        DayDotState.lateComplete => 'Completed late',
        DayDotState.none => '',
      },
      child: CustomPaint(
        painter:
            _DotPainter(color: color, filled: state == DayDotState.allComplete),
        size: const Size(6, 6),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  final Color color;
  final bool filled;

  const _DotPainter({required this.color, required this.filled});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final paint = Paint()..color = color;
    if (filled) {
      canvas.drawCircle(center, radius, paint);
    } else {
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 1.5;
      canvas.drawCircle(center, radius - 0.75, paint);
    }
  }

  @override
  bool shouldRepaint(_DotPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}
