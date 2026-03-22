// Theme provider — reads/writes AppThemeVariant to SharedPreferences.
// DEC-005, FL-009.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme/app_colors.dart';

const _kThemeKey = 'theme';

/// Notifier for theme state. Persists choice to SharedPreferences.
class ThemeNotifier extends Notifier<AppThemeVariant> {
  @override
  AppThemeVariant build() =>
      AppThemeVariant.paper; // default; overwritten in main.dart

  /// Load saved theme from SharedPreferences.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kThemeKey);
    if (raw == 'night') {
      state = AppThemeVariant.night;
    } else if (raw == 'dark') {
      state = AppThemeVariant.dark;
    } else {
      state = AppThemeVariant.paper;
    }
  }

  /// Set to a specific variant.
  Future<void> setTheme(AppThemeVariant variant) async {
    state = variant;
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeKey, state.name);
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, AppThemeVariant>(
  ThemeNotifier.new,
);
