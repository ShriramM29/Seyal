// UI_SPEC.md — StreakBadge widget. Shows 🔥 N. Milestone flash animation.
import 'package:flutter/material.dart';

/// Displays a streak count with 🔥 emoji.
/// If triggerMilestone is true, plays a brightness burst animation (600ms).
class StreakBadge extends StatefulWidget {
  final int streak;
  final bool triggerMilestone;
  final bool animationsEnabled;

  const StreakBadge({
    super.key,
    required this.streak,
    this.triggerMilestone = false,
    this.animationsEnabled = true,
  });

  @override
  State<StreakBadge> createState() => _StreakBadgeState();
}

class _StreakBadgeState extends State<StreakBadge>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  bool _hasTriggered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _glowAnimation = Tween<double>(begin: 1.0, end: 2.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(StreakBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerMilestone && !_hasTriggered) {
      _hasTriggered = true;
      if (widget.animationsEnabled &&
          !MediaQuery.of(context).disableAnimations) {
        _controller.forward(from: 0).then((_) => _controller.reverse());
      }
    }
    if (!widget.triggerMilestone) {
      _hasTriggered = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.streak <= 0) return const SizedBox(width: 40, height: 40);

    return SizedBox(
      width: 40,
      height: 40,
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (_, __) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '🔥',
                style: TextStyle(
                  fontSize: 14 *
                      (_controller.isAnimating
                          ? _glowAnimation.value.clamp(1.0, 1.4)
                          : 1.0),
                ),
              ),
              Text(
                '${widget.streak}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Syne',
                  height: 1,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
