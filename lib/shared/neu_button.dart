// UI_SPEC.md Section 6 â€” NeuButton with 4 states: default, pressed, disabled, loading.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/neu_decoration.dart';

/// Neumorphic button widget. Minimum touch target 48Ã—48dp.
/// States: default (raised), pressed (inset, 120ms), disabled (40% opacity), loading.
class NeuButton extends StatefulWidget {
  final String? label;
  final Widget? child;
  final VoidCallback? onTap;
  final bool loading;
  final bool disabled;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double? minWidth;
  final double? minHeight;
  final TextStyle? textStyle;

  const NeuButton({
    super.key,
    this.label,
    this.child,
    this.onTap,
    this.loading = false,
    this.disabled = false,
    this.radius = 20.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    this.minWidth,
    this.minHeight,
    this.textStyle,
  }) : assert(label != null || child != null,
            'NeuButton requires either label or child');

  @override
  State<NeuButton> createState() => _NeuButtonState();
}

class _NeuButtonState extends State<NeuButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pressAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _pressAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails _) {
    if (!widget.disabled && !widget.loading) {
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails _) {
    _controller.reverse();
    if (!widget.disabled && !widget.loading && widget.onTap != null) {
      widget.onTap!();
    }
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _tokensFromContext(context);

    return Opacity(
      opacity: widget.disabled ? 0.4 : 1.0,
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: AnimatedBuilder(
          animation: _pressAnimation,
          builder: (context, _) {
            final isPressed = _pressAnimation.value > 0.5 || widget.loading;
            final decoration = neuDecoration(
              tokens: tokens,
              style: isPressed ? NeuStyle.inset : NeuStyle.raised,
              radius: widget.radius,
            );
            return Container(
              constraints: BoxConstraints(
                minWidth: widget.minWidth ?? 48,
                minHeight: widget.minHeight ?? 48,
              ),
              padding: widget.padding,
              decoration: decoration,
              child: widget.loading
                  ? Center(
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: tokens.textPrimary,
                        ),
                      ),
                    )
                  : (widget.child ??
                      Text(
                        widget.label!,
                        style: widget.textStyle ??
                            TextStyle(
                              color: tokens.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                        textAlign: TextAlign.center,
                      )),
            );
          },
        ),
      ),
    );
  }

  static AppColorTokens _tokensFromContext(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>()!;
  }
}

/// Circular FAB variant of NeuButton.
class NeuFab extends StatelessWidget {
  final VoidCallback? onTap;
  final String tooltip;

  const NeuFab({
    super.key,
    this.onTap,
    this.tooltip = 'New Task',
  });

  @override
  Widget build(BuildContext context) {
    final tokens = Theme.of(context).extension<AppColorTokens>()!;
    return Tooltip(
      message: tooltip,
      child: NeuButton(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap?.call();
        },
        radius: 28,
        padding: EdgeInsets.zero,
        minWidth: 56,
        minHeight: 56,
        child: SizedBox(
          width: 56,
          height: 56,
          child: Center(
            child: Text(
              '+',
              style: TextStyle(
                color: tokens.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
