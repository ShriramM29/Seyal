// FL-001 — App startup flow. Initializes services, detects first launch,
// loads settings, then renders the app.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/database/isar_service.dart';
import 'core/notifications/notification_service.dart';
import 'core/services/onboarding_service.dart';
import 'providers/settings_provider.dart';
import 'providers/theme_provider.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Step 2 & 3: Initialize Database and Notifications concurrently.
  await Future.wait([
    IsarService.instance.init(),
    NotificationService.instance.init(),
  ]);

  // Step 4: First launch detection.
  final prefs = await SharedPreferences.getInstance();
  final isFirstLaunch = prefs.getBool('firstLaunch') ?? true;
  if (isFirstLaunch) {
    await const OnboardingService().insertSampleTasks();
    await prefs.setBool('firstLaunch', false);
  }

  runApp(
    const ProviderScope(
      child: SeyalAppLoader(),
    ),
  );
}

/// Loads settings before rendering the app to avoid flicker.
class SeyalAppLoader extends ConsumerWidget {
  const SeyalAppLoader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Eagerly initialize settings and theme from SharedPreferences.
    // Using FutureBuilder to handle async load before first frame.
    return FutureBuilder<void>(
      future: _loadPrefs(ref),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show a minimal blank screen while loading (avoids flash).
          return const MaterialApp(
            home: Scaffold(
              backgroundColor: Color(0xFFF0EBE0),
            ),
          );
        }
        return const SeyalApp();
      },
    );
  }

  Future<void> _loadPrefs(WidgetRef ref) async {
    await Future.wait([
      ref.read(settingsProvider.notifier).load(),
      ref.read(themeProvider.notifier).load(),
    ]);
  }
}
