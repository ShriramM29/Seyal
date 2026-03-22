// Settings provider — persists all app settings to SharedPreferences.
// FL-001 Step 5, UI_SPEC.md Settings Screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'task_provider.dart';

/// All app settings in one immutable value object.
class AppSettings {
  final bool animationsEnabled;
  final String fontSize; // 'small' | 'medium' | 'large'
  final bool smartSortEnabled;
  final String userName;
  final bool taskRemindersEnabled;
  final bool streakAlertsEnabled;
  final bool dailyDigestEnabled;
  final String defaultRepeat; // 'once' | 'daily' | 'weekdays'
  final String accentColor; // 'teal' | 'blue' | 'purple' | 'orange' | 'green'

  const AppSettings({
    this.animationsEnabled = true,
    this.fontSize = 'medium',
    this.smartSortEnabled = true,
    this.userName = '',
    this.taskRemindersEnabled = true,
    this.streakAlertsEnabled = true,
    this.dailyDigestEnabled = true,
    this.defaultRepeat = 'once',
    this.accentColor = 'teal',
  });

  AppSettings copyWith({
    bool? animationsEnabled,
    String? fontSize,
    bool? smartSortEnabled,
    String? userName,
    bool? taskRemindersEnabled,
    bool? streakAlertsEnabled,
    bool? dailyDigestEnabled,
    String? defaultRepeat,
    String? accentColor,
  }) {
    return AppSettings(
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      fontSize: fontSize ?? this.fontSize,
      smartSortEnabled: smartSortEnabled ?? this.smartSortEnabled,
      userName: userName ?? this.userName,
      taskRemindersEnabled: taskRemindersEnabled ?? this.taskRemindersEnabled,
      streakAlertsEnabled: streakAlertsEnabled ?? this.streakAlertsEnabled,
      dailyDigestEnabled: dailyDigestEnabled ?? this.dailyDigestEnabled,
      defaultRepeat: defaultRepeat ?? this.defaultRepeat,
      accentColor: accentColor ?? this.accentColor,
    );
  }

  /// Font scale multiplier based on fontSize setting.
  double get fontScaleFactor {
    switch (fontSize) {
      case 'small':
        return 0.85;
      case 'large':
        return 1.15;
      default:
        return 1.0;
    }
  }

  /// Map string accentColor to a Flutter Color
  Color get accentColorValue {
    switch (accentColor) {
      case 'blue':
        return const Color(0xFF00E5FF); // Neon Cyan
      case 'purple':
        return const Color(0xFFD500F9); // Neon Purple
      case 'orange':
        return const Color(0xFFFF3D00); // Neon Orange
      case 'green':
        return const Color(0xFF00E676); // Neon Green
      case 'teal':
      default:
        return const Color(0xFF1DE9B6); // Neon Teal
    }
  }
}

// SharedPreferences keys
const _kAnimations = 'animationsEnabled';
const _kFontSize = 'fontSize';
const _kSmartSort = 'smartSortEnabled';
const _kUserName = 'userName';
const _kTaskReminders = 'taskRemindersEnabled';
const _kStreakAlerts = 'streakAlertsEnabled';
const _kDailyDigest = 'dailyDigestEnabled';
const _kDefaultRepeat = 'defaultRepeat';
const _kAccentColor = 'accentColor';

/// Notifier for all settings. Call load() on startup.
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = AppSettings(
      animationsEnabled: prefs.getBool(_kAnimations) ?? true,
      fontSize: prefs.getString(_kFontSize) ?? 'medium',
      smartSortEnabled: prefs.getBool(_kSmartSort) ?? true,
      userName: prefs.getString(_kUserName) ?? '',
      taskRemindersEnabled: prefs.getBool(_kTaskReminders) ?? true,
      streakAlertsEnabled: prefs.getBool(_kStreakAlerts) ?? true,
      dailyDigestEnabled: prefs.getBool(_kDailyDigest) ?? true,
      defaultRepeat: prefs.getString(_kDefaultRepeat) ?? 'once',
      accentColor: prefs.getString(_kAccentColor) ?? 'teal',
    );
  }

  Future<void> setAnimationsEnabled(bool value) async {
    state = state.copyWith(animationsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAnimations, value);
  }

  Future<void> setFontSize(String value) async {
    state = state.copyWith(fontSize: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFontSize, value);
  }

  Future<void> setSmartSortEnabled(bool value) async {
    state = state.copyWith(smartSortEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSmartSort, value);
  }

  Future<void> setUserName(String value) async {
    state = state.copyWith(userName: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserName, value);
  }

  Future<void> setTaskRemindersEnabled(bool value) async {
    state = state.copyWith(taskRemindersEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kTaskReminders, value);
    ref.read(taskMutationProvider.notifier).syncNotifications();
  }

  Future<void> setStreakAlertsEnabled(bool value) async {
    state = state.copyWith(streakAlertsEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kStreakAlerts, value);
    ref.read(taskMutationProvider.notifier).syncNotifications();
  }

  Future<void> setDailyDigestEnabled(bool value) async {
    state = state.copyWith(dailyDigestEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kDailyDigest, value);
    ref.read(taskMutationProvider.notifier).syncNotifications();
  }

  Future<void> setDefaultRepeat(String value) async {
    state = state.copyWith(defaultRepeat: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kDefaultRepeat, value);
  }

  Future<void> setAccentColor(String value) async {
    state = state.copyWith(accentColor: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAccentColor, value);
  }

  /// Reset all settings to defaults (used in FL-015 Reset All Data).
  Future<void> resetToDefaults() async {
    state = const AppSettings();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAnimations, true);
    await prefs.remove(_kFontSize);
    await prefs.remove(_kSmartSort);
    await prefs.remove(_kUserName);
    await prefs.remove(_kTaskReminders);
    await prefs.remove(_kStreakAlerts);
    await prefs.remove(_kDailyDigest);
    await prefs.remove(_kDefaultRepeat);
    await prefs.remove(_kAccentColor);
    ref.read(taskMutationProvider.notifier).syncNotifications();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
