// UI_SPEC.md Section 3 & Global UI Rules — ThemeData for Paper and AMOLED.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Builds a [ThemeData] for the given [AppThemeVariant].
ThemeData buildTheme(AppThemeVariant variant) {
  final tokens = variant.tokens;
  final textPrimary = tokens.textPrimary;
  final textMuted = tokens.textMuted;
  final bg = tokens.background;

  final textTheme = GoogleFonts.dmSansTextTheme().copyWith(
    displayLarge: GoogleFonts.syne(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      color: textPrimary,
    ),
    displayMedium: GoogleFonts.syne(
      fontSize: 28,
      fontWeight: FontWeight.w700,
      color: textPrimary,
    ),
    displaySmall: GoogleFonts.syne(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: textPrimary,
    ),
    headlineLarge: GoogleFonts.syne(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: textPrimary,
    ),
    headlineMedium: GoogleFonts.syne(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: textPrimary,
    ),
    headlineSmall: GoogleFonts.syne(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: textPrimary,
    ),
    titleLarge: GoogleFonts.dmSans(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: textPrimary,
    ),
    titleMedium: GoogleFonts.dmSans(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: textPrimary,
    ),
    titleSmall: GoogleFonts.dmSans(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: textMuted,
    ),
    bodyLarge: GoogleFonts.dmSans(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: textPrimary,
    ),
    bodyMedium: GoogleFonts.dmSans(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: textPrimary,
    ),
    bodySmall: GoogleFonts.dmSans(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: textMuted,
    ),
    labelLarge: GoogleFonts.dmSans(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: textPrimary,
    ),
    labelMedium: GoogleFonts.dmSans(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: textMuted,
    ),
    labelSmall: GoogleFonts.dmSans(
      fontSize: 10,
      fontWeight: FontWeight.w400,
      color: textMuted,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme(
      brightness: variant.isPaper ? Brightness.light : Brightness.dark,
      primary: textPrimary,
      onPrimary: bg,
      secondary: textMuted,
      onSecondary: bg,
      error: tokens.errorTextColor,
      onError: bg,
      surface: tokens.surface,
      onSurface: textPrimary,
    ),
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      foregroundColor: textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: GoogleFonts.syne(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: textPrimary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: tokens.errorSnackbarColor,
      contentTextStyle: GoogleFonts.dmSans(
        color: Colors.white,
        fontSize: 14,
      ),
    ),
    // Removed dialogBackgroundColor — use cardColor instead
    cardColor: tokens.surface,
    iconTheme: IconThemeData(color: textPrimary, size: 24),
    dividerColor: textMuted.withAlpha(51),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      },
    ),
    extensions: [tokens],
  );
}

/// Extension to retrieve ThemeData directly from variant.
extension AppThemeVariantTheme on AppThemeVariant {
  ThemeData get themeData => buildTheme(this);
}
