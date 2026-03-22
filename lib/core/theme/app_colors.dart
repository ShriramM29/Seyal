// UI_SPEC.md Section 3 — Theme token definitions for Paper and AMOLED themes.
import 'package:flutter/material.dart';

/// Immutable color token set for a single theme variant.
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  final Color background;
  final Color surface;
  final Color shadowLight;
  final Color shadowDark;
  final Color textPrimary;
  final Color textMuted;
  final Color errorTextColor;
  final Color errorSnackbarColor;

  const AppColorTokens({
    required this.background,
    required this.surface,
    required this.shadowLight,
    required this.shadowDark,
    required this.textPrimary,
    required this.textMuted,
    required this.errorTextColor,
    required this.errorSnackbarColor,
  });

  @override
  AppColorTokens copyWith({
    Color? background,
    Color? surface,
    Color? shadowLight,
    Color? shadowDark,
    Color? textPrimary,
    Color? textMuted,
    Color? errorTextColor,
    Color? errorSnackbarColor,
  }) {
    return AppColorTokens(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      shadowLight: shadowLight ?? this.shadowLight,
      shadowDark: shadowDark ?? this.shadowDark,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      errorTextColor: errorTextColor ?? this.errorTextColor,
      errorSnackbarColor: errorSnackbarColor ?? this.errorSnackbarColor,
    );
  }

  @override
  ThemeExtension<AppColorTokens> lerp(
      ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      shadowLight: Color.lerp(shadowLight, other.shadowLight, t)!,
      shadowDark: Color.lerp(shadowDark, other.shadowDark, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      errorTextColor: Color.lerp(errorTextColor, other.errorTextColor, t)!,
      errorSnackbarColor:
          Color.lerp(errorSnackbarColor, other.errorSnackbarColor, t)!,
    );
  }
}

const AppColorTokens kPaperTokens = AppColorTokens(
  background: Color(0xFFFDFDFD),
  surface: Color(0xFFFFFFFF),
  shadowLight: Color(0xFFFFFFFF),
  shadowDark: Color(0xFFB0B0B0), // Darker grey for stronger neumorphism
  textPrimary: Color(0xFF000000),
  textMuted: Color(0xFF757575),
  errorTextColor: Color(0xFFFF0000),
  errorSnackbarColor: Color(0xFFFFFFFF),
);

/// Normal dark mode tokens
const AppColorTokens kDarkTokens = AppColorTokens(
  background: Color(0xFF1E1E2C),
  surface: Color(0xFF232336),
  shadowLight: Color(0xFF32324C),
  shadowDark: Color(0xFF141420),
  textPrimary: Color(0xFFFFFFFF),
  textMuted: Color(0xFF9E9EA7),
  errorTextColor: Color(0xFFFF6B6B),
  errorSnackbarColor: Color(0xFF32324C),
);

/// AMOLED theme tokens (Complete dark)
const AppColorTokens kNightTokens = AppColorTokens(
  background: Color(0xFF000000),
  surface: Color(0xFF121212), // Slightly lighter so black shadows are visible
  shadowLight: Color(0xFF1E1E1E), // Lighter top edge
  shadowDark: Color(0xFF000000), // Black shadow
  textPrimary: Color(0xFFFFFFFF),
  textMuted: Color(0xFF757575),
  errorTextColor: Color(0xFFFF5252),
  errorSnackbarColor: Color(0xFF1A1A1A),
);

/// Backward compatibility alias
const kAmoledTokens = kNightTokens;

/// Theme variant enum.
enum AppThemeVariant { paper, dark, night }

/// Extension to retrieve tokens from a variant.
extension AppThemeVariantExt on AppThemeVariant {
  AppColorTokens get tokens {
    switch (this) {
      case AppThemeVariant.paper:
        return kPaperTokens;
      case AppThemeVariant.dark:
        return kDarkTokens;
      case AppThemeVariant.night:
        return kNightTokens;
    }
  }

  bool get isPaper => this == AppThemeVariant.paper;
}
