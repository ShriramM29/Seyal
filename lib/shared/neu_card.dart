// UI_SPEC.md â€” NeuCard shared widget. Neumorphic card with raised/inset/subtle states.
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/neu_decoration.dart';

/// A neumorphic container widget.
/// All card-like surfaces in Seyal use this widget.
class NeuCard extends StatelessWidget {
  final Widget child;
  final NeuStyle style;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Clip clipBehavior;

  const NeuCard({
    super.key,
    required this.child,
    this.style = NeuStyle.raised,
    this.radius = 20.0,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.backgroundColor,
    this.clipBehavior = Clip.none,
  });

  const NeuCard.inset({
    super.key,
    required this.child,
    this.radius = 20.0,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.backgroundColor,
    this.clipBehavior = Clip.none,
  }) : style = NeuStyle.inset;

  const NeuCard.subtle({
    super.key,
    required this.child,
    this.radius = 20.0,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.onTap,
    this.backgroundColor,
    this.clipBehavior = Clip.none,
  }) : style = NeuStyle.subtle;

  @override
  Widget build(BuildContext context) {
    final tokens = _tokensFromContext(context);
    final decoration = neuDecoration(
      tokens: tokens,
      style: style,
      radius: radius,
      backgroundColor: backgroundColor,
    );

    Widget card = Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      clipBehavior: clipBehavior,
      decoration: decoration,
      child: child,
    );

    if (onTap != null) {
      card = GestureDetector(
        onTap: onTap,
        child: card,
      );
    }

    return card;
  }

  static AppColorTokens _tokensFromContext(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>()!;
  }
}
