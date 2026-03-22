// UI_SPEC.md — WeekBarChart: animated 7-bar completion chart.
// CustomPainter. 80dp height. animationsEnabled guard. Semantics wrapper.
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class WeekBarChart extends StatefulWidget {
  final DateTime weekStart; // Monday
  final Map<String, int> completionData;
  final bool animationsEnabled;
  final double maxBarHeight;

  const WeekBarChart({
    super.key,
    required this.weekStart,
    required this.completionData,
    this.animationsEnabled = true,
    this.maxBarHeight = 80,
  });

  @override
  State<WeekBarChart> createState() => _WeekBarChartState();
}

class _WeekBarChartState extends State<WeekBarChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    if (widget.animationsEnabled) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(WeekBarChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.completionData != widget.completionData) {
      if (widget.animationsEnabled) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;

    // Build bar values for each day
    final bars = List.generate(7, (i) {
      final date = widget.weekStart.add(Duration(days: i));
      final key = _dateKey(date);
      return widget.completionData[key] ?? 0;
    });
    final maxVal = bars.reduce(math.max).toDouble();

    return Semantics(
      label: 'Weekly completion chart',
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) {
          return SizedBox(
            height: widget.maxBarHeight,
            child: CustomPaint(
              painter: _BarChartPainter(
                bars: bars,
                maxVal: maxVal > 0 ? maxVal : 1,
                progress: widget.animationsEnabled ? _animation.value : 1.0,
                fillColor: tokens.textPrimary,
                trackColor: tokens.textMuted.withAlpha(51),
              ),
              size: Size.infinite,
            ),
          );
        },
      ),
    );
  }

  static String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

class _BarChartPainter extends CustomPainter {
  final List<int> bars;
  final double maxVal;
  final double progress; // 0.0–1.0 for animation
  final Color fillColor;
  final Color trackColor;

  const _BarChartPainter({
    required this.bars,
    required this.maxVal,
    required this.progress,
    required this.fillColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final barCount = bars.length;
    const spacing = 6.0;
    final barWidth = (size.width - spacing * (barCount - 1)) / barCount;
    final maxHeight = size.height - 16; // Leave space for day labels

    for (int i = 0; i < barCount; i++) {
      final x = i * (barWidth + spacing);
      final targetHeight = (bars[i] / maxVal) * maxHeight;
      final height = targetHeight * progress;

      // Track (full height, subtle)
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, 0, barWidth, maxHeight),
        const Radius.circular(4),
      );
      canvas.drawRRect(trackRect, Paint()..color = trackColor);

      // Fill (animated)
      if (height > 0) {
        final fillRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, maxHeight - height, barWidth, height),
          const Radius.circular(4),
        );
        canvas.drawRRect(
          fillRect,
          Paint()..color = fillColor.withAlpha(200),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BarChartPainter oldDelegate) =>
      oldDelegate.bars != bars ||
      oldDelegate.progress != progress ||
      oldDelegate.fillColor != fillColor;
}
