// App root — MaterialApp with animated theme and adaptive shell routing.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/neu_decoration.dart';
import 'providers/theme_provider.dart';
import 'providers/settings_provider.dart';
import 'features/home/home_screen.dart';
import 'features/calendar/calendar_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/task_form/task_form_screen.dart';
import 'providers/task_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/notifications/notification_service.dart';

class SeyalApp extends ConsumerWidget {
  const SeyalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeVariant = ref.watch(themeProvider);
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Seyal',
      debugShowCheckedModeBanner: false,
      theme: themeVariant.themeData,
      home: const SeyalShell(),
      builder: (context, child) {
        if (settings.animationsEnabled) return child!;
        // Disable all animations when setting is off
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        );
      },
      onGenerateRoute: (routeSettings) {
        if (routeSettings.name == '/task-form') {
          return PageRouteBuilder<void>(
            pageBuilder: (_, __, ___) =>
                TaskFormScreen(task: routeSettings.arguments),
            transitionsBuilder: (ctx, animation, _, widget) {
              final noAnim = MediaQuery.of(ctx).disableAnimations;
              if (noAnim) return widget;
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                    CurvedAnimation(parent: animation, curve: Curves.easeOut)),
                child: widget,
              );
            },
          );
        }
        return null;
      },
    );
  }
}

// ─── Shell ────────────────────────────────────────────────────────────────────

class SeyalShell extends ConsumerStatefulWidget {
  const SeyalShell({super.key});

  @override
  ConsumerState<SeyalShell> createState() => _SeyalShellState();
}

class _SeyalShellState extends ConsumerState<SeyalShell> {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    CalendarScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _checkFirstLaunchPermission();
  }

  Future<void> _checkFirstLaunchPermission() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAsked = prefs.getBool('hasAskedNotifPermission') ?? false;
    if (!hasAsked) {
      await NotificationService.instance.requestPermission();
      await prefs.setBool('hasAskedNotifPermission', true);
    }
  }

  void _onNavTap(int index) {
    if (index == 0) {
      final now = DateTime.now();
      ref.read(selectedDateProvider.notifier).state =
          DateTime(now.year, now.month, now.day);
    }
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _openTaskForm([Object? task]) {
    final noAnim = MediaQuery.of(context).disableAnimations;
    Navigator.of(context).push(
      noAnim
          ? MaterialPageRoute<void>(builder: (_) => TaskFormScreen(task: task))
          : PageRouteBuilder<void>(
              pageBuilder: (_, __, ___) => TaskFormScreen(task: task),
              transitionsBuilder: (_, anim, __, child) => SlideTransition(
                position: Tween<Offset>(
                        begin: const Offset(0, 1), end: Offset.zero)
                    .animate(
                        CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                child: child,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.of(context).size.width >= 600;
    final tokens = Theme.of(context).extension<AppColorTokens>()!;

    if (isTablet) {
      return Scaffold(
        backgroundColor: tokens.background,
        body: Row(
          children: [
            _buildRail(tokens),
            Expanded(child: _screens[_currentIndex]),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: tokens.background,
      body: _screens[_currentIndex],
      bottomNavigationBar: _buildBottomNav(tokens),
      floatingActionButton: _currentIndex == 0 ? _buildFab(tokens) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildBottomNav(AppColorTokens tokens) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 20),
      child: Container(
        decoration:
            neuDecoration(tokens: tokens, style: NeuStyle.raised, radius: 30),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home,
                label: 'Today',
                index: 0,
                currentIndex: _currentIndex,
                tokens: tokens,
                onTap: _onNavTap),
            _NavItem(
                icon: Icons.calendar_month_outlined,
                activeIcon: Icons.calendar_month,
                label: 'Calendar',
                index: 1,
                currentIndex: _currentIndex,
                tokens: tokens,
                onTap: _onNavTap),
            _NavItem(
                icon: Icons.settings_outlined,
                activeIcon: Icons.settings,
                label: 'Settings',
                index: 2,
                currentIndex: _currentIndex,
                tokens: tokens,
                onTap: _onNavTap),
          ],
        ),
      ),
    );
  }

  Widget _buildRail(AppColorTokens tokens) {
    return Container(
      width: 80,
      decoration:
          neuDecoration(tokens: tokens, style: NeuStyle.raised, radius: 0),
      child: Column(
        children: [
          const SizedBox(height: 32),
          _NavItem(
              icon: Icons.home_outlined,
              activeIcon: Icons.home,
              label: 'Today',
              index: 0,
              currentIndex: _currentIndex,
              tokens: tokens,
              onTap: _onNavTap,
              vertical: true),
          const SizedBox(height: 8),
          _NavItem(
              icon: Icons.calendar_month_outlined,
              activeIcon: Icons.calendar_month,
              label: 'Calendar',
              index: 1,
              currentIndex: _currentIndex,
              tokens: tokens,
              onTap: _onNavTap,
              vertical: true),
          const SizedBox(height: 8),
          _NavItem(
              icon: Icons.settings_outlined,
              activeIcon: Icons.settings,
              label: 'Settings',
              index: 2,
              currentIndex: _currentIndex,
              tokens: tokens,
              onTap: _onNavTap,
              vertical: true),
          const Spacer(),
          if (_currentIndex == 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: _buildFab(tokens),
            ),
        ],
      ),
    );
  }

  Widget _buildFab(AppColorTokens tokens) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Semantics(
          label: 'New Task',
          button: true,
          child: GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              _openTaskForm(null);
            },
            child: Container(
              width: 56,
              height: 56,
              decoration: neuDecoration(
                  tokens: tokens, style: NeuStyle.raised, radius: 28),
              child: Center(
                child: Icon(Icons.add, color: tokens.textPrimary, size: 28),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Navigation item ──────────────────────────────────────────────────────────

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int currentIndex;
  final AppColorTokens tokens;
  final ValueChanged<int> onTap;
  final bool vertical;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.tokens,
    required this.onTap,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = currentIndex == index;
    return Semantics(
      label: label,
      selected: isActive,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap(index);
        },
        child: Container(
          width: vertical ? 56 : null,
          constraints: BoxConstraints(
              minWidth: vertical ? 56 : 64, minHeight: vertical ? 64 : 48),
          decoration: neuDecoration(
            tokens: tokens,
            style: NeuStyle.inset,
            radius: 24,
            backgroundColor: isActive
                ? tokens.textPrimary.withAlpha(15)
                : Colors.transparent,
            borderColor: isActive ? tokens.textPrimary : Colors.transparent,
          ),
          padding:
              EdgeInsets.symmetric(horizontal: vertical ? 0 : 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isActive ? activeIcon : icon,
                color: isActive ? tokens.textPrimary : tokens.textMuted,
                size: 24,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? tokens.textPrimary : tokens.textMuted,
                  fontSize: vertical ? 9 : 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
