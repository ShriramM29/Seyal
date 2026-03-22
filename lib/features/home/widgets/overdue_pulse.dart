// UI_SPEC.md — OverduePulse: animated border glow for overdue tasks.
// Opacity 0.3→0→0.3 repeating at 1500ms. Only shown when task is overdue.
import 'package:flutter/material.dart';

/// Wraps a child with a pulsing border overlay when the task is overdue.
/// Animation: textPrimary @ 30% opacity, 0.3→0→0.3, 1500ms, repeating.
class OverduePulse extends StatefulWidget {
  final Widget child;
  final bool isOverdue;
  final bool animationsEnabled;
  final Color color;
  final double borderRadius;

  const OverduePulse({
    super.key,
    required this.child,
    required this.isOverdue,
    required this.color,
    this.animationsEnabled = true,
    this.borderRadius = 20.0,
  });

  @override
  State<OverduePulse> createState() => _OverduePulseState();
}

class _OverduePulseState extends State<OverduePulse>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _opacityAnimation = Tween<double>(begin: 0.30, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _startIfNeeded();
  }

  @override
  void didUpdateWidget(OverduePulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _startIfNeeded();
  }

  void _startIfNeeded() {
    if (widget.isOverdue &&
        widget.animationsEnabled &&
        !MediaQuery.of(context).disableAnimations) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isOverdue) return widget.child;

    return AnimatedBuilder(
      animation: _opacityAnimation,
      builder: (_, child) {
        return Stack(
          children: [
            child!,
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                    border: Border.all(
                      color: widget.color
                          .withAlpha((_opacityAnimation.value * 255).round()),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}
