// UI_SPEC.md — ProgressRing CustomPainter.
// Inset groove + arc fill clockwise + ambient 24-hour arc.
// Semantics wrapper required. RepaintBoundary used by parent.
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// CustomPainter for the circular progress ring.
class ProgressRingPainter extends CustomPainter {
  final double progress; // 0.0–1.0
  final Color trackColor;
  final Color fillColor;
  final Color ambientColor;
  final double strokeWidth;

  const ProgressRingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
    required this.ambientColor,
    this.strokeWidth = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - (strokeWidth / 2);

    // Draw inset groove (track)
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    // Draw ambient 24-hour arc (very subtle — shows how far through the day we are)
    final now = DateTime.now();
    final secondsInDay = now.hour * 3600 + now.minute * 60 + now.second;
    final dayProgress = secondsInDay / 86400.0;
    final ambientPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.5
      ..color = ambientColor
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * dayProgress,
      false,
      ambientPaint,
    );

    // Draw progress arc (clockwise from top)
    if (progress > 0) {
      final fillPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = fillColor
            .withAlpha((((0.4 + 0.6 * progress) * 255).round()).clamp(0, 255))
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.ambientColor != ambientColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// The progress ring widget. Wraps painter with Semantics.
class ProgressRing extends StatefulWidget {
  final double progress; // 0.0–1.0
  final int completedCount;
  final int totalCount;
  final bool animate;
  final Color accentColor;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.completedCount,
    required this.totalCount,
    required this.accentColor,
    this.animate = true,
  });

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _previousProgress = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _animation = Tween<double>(
      begin: 0,
      end: widget.progress,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    if (widget.animate) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(ProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _previousProgress = oldWidget.progress;
      _animation = Tween<double>(
        begin: _previousProgress,
        end: widget.progress,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
      if (widget.animate && !MediaQuery.of(context).disableAnimations) {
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
    final theme = Theme.of(context);
    final textPrimary = theme.colorScheme.onSurface;
    final textMuted = theme.colorScheme.secondary;
    final percent = (widget.progress * 100).round();

    return RepaintBoundary(
      child: Semantics(
        label:
            'Progress: $percent% complete, ${widget.completedCount} of ${widget.totalCount} tasks done',
        child: SizedBox(
          width: 72,
          height: 72,
          child: widget.animate
              ? AnimatedBuilder(
                  animation: _animation,
                  builder: (_, __) {
                    return _buildRing(context, _animation.value, textPrimary,
                        textMuted, percent);
                  },
                )
              : _buildRing(
                  context, widget.progress, textPrimary, textMuted, percent),
        ),
      ),
    );
  }

  Widget _buildRing(BuildContext context, double progress, Color textPrimary,
      Color textMuted, int percent) {
    return CustomPaint(
      painter: ProgressRingPainter(
        progress: progress,
        trackColor: textMuted.withAlpha(51),
        fillColor: Colors.greenAccent,
        ambientColor: textMuted.withAlpha(38),
        strokeWidth: 8,
      ),
      child: Center(
        child: Text(
          '$percent%',
          style: TextStyle(
            color: textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            fontFamily: 'Syne',
          ),
        ),
      ),
    );
  }
}
