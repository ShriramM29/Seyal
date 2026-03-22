// UI_SPEC.md Section 4 — Neumorphic shadow system.
import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter_inset_box_shadow/flutter_inset_box_shadow.dart';
import 'app_colors.dart';

/// Neumorphic decoration variants.
enum NeuStyle { raised, inset, subtle, flat }

/// Returns a BoxDecoration with neumorphic shadows for the given style and tokens.
BoxDecoration neuDecoration({
  required AppColorTokens tokens,
  NeuStyle style = NeuStyle.raised,
  double radius = 30.0,
  Color? backgroundColor,
  Color? borderColor,
}) {
  final bg = backgroundColor ?? tokens.surface;

  List<BoxShadow> shadows = [];
  if (style == NeuStyle.raised) {
    shadows = [
      BoxShadow(
        color: Color.alphaBlend(
            tokens.shadowDark.withAlpha(200), Colors.black.withAlpha(80)),
        offset: const Offset(10, 10),
        blurRadius: 20,
      ),
      BoxShadow(
        color: Color.alphaBlend(
            tokens.shadowLight.withAlpha(230), Colors.white.withAlpha(100)),
        offset: const Offset(-10, -10),
        blurRadius: 20,
      )
    ];
  } else if (style == NeuStyle.inset) {
    shadows = [
      BoxShadow(
        color: Color.alphaBlend(
            tokens.shadowDark.withAlpha(220), Colors.black.withAlpha(90)),
        offset: const Offset(7, 7),
        blurRadius: 18,
        inset: true,
      ),
      BoxShadow(
        color: Color.alphaBlend(
            tokens.shadowLight.withAlpha(190), Colors.white.withAlpha(100)),
        offset: const Offset(-7, -7),
        blurRadius: 18,
        inset: true,
      )
    ];
  }

  return BoxDecoration(
    color: bg,
    borderRadius: BorderRadius.circular(radius),
    border:
        borderColor != null ? Border.all(color: borderColor, width: 1.0) : null,
    boxShadow: shadows,
  );
}
