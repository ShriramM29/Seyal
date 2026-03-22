// UI_SPEC.md â€” Bottom navigation bar (phone) and Navigation rail (tablet â‰¥600dp).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/neu_decoration.dart';

/// Bottom navigation bar for phones. 3 tabs: Today, Calendar, Settings.
/// Active tab shows inset pill behind icon.
class SeyalBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const SeyalBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = _tokensFromContext(context);

    return Container(
      decoration:
          neuDecoration(tokens: tokens, style: NeuStyle.raised, radius: 0),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom + 4,
        top: 8,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Today',
            index: 0,
            currentIndex: currentIndex,
            tokens: tokens,
            onTap: onTap,
          ),
          _NavItem(
            icon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month,
            label: 'Calendar',
            index: 1,
            currentIndex: currentIndex,
            tokens: tokens,
            onTap: onTap,
          ),
          _NavItem(
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
            label: 'Settings',
            index: 2,
            currentIndex: currentIndex,
            tokens: tokens,
            onTap: onTap,
          ),
        ],
      ),
    );
  }

  static AppColorTokens _tokensFromContext(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>()!;
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int currentIndex;
  final AppColorTokens tokens;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.tokens,
    required this.onTap,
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
          constraints: const BoxConstraints(minWidth: 64, minHeight: 48),
          decoration: isActive
              ? neuDecoration(tokens: tokens, style: NeuStyle.inset, radius: 16)
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                  fontSize: 10,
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

/// Navigation rail for tablets (â‰¥600dp width).
class SeyalNavigationRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onFabTap;

  const SeyalNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.onFabTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = _tokensFromContext(context);

    return Container(
      width: 80,
      decoration:
          neuDecoration(tokens: tokens, style: NeuStyle.raised, radius: 0),
      child: Column(
        children: [
          const SizedBox(height: 32),
          _RailItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Today',
            index: 0,
            currentIndex: currentIndex,
            tokens: tokens,
            onTap: onTap,
          ),
          const SizedBox(height: 8),
          _RailItem(
            icon: Icons.calendar_month_outlined,
            activeIcon: Icons.calendar_month,
            label: 'Calendar',
            index: 1,
            currentIndex: currentIndex,
            tokens: tokens,
            onTap: onTap,
          ),
          const SizedBox(height: 8),
          _RailItem(
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
            label: 'Settings',
            index: 2,
            currentIndex: currentIndex,
            tokens: tokens,
            onTap: onTap,
          ),
          const Spacer(),
          if (onFabTap != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Tooltip(
                message: 'New Task',
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onFabTap!();
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: neuDecoration(
                      tokens: tokens,
                      style: NeuStyle.raised,
                      radius: 28,
                    ),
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
              ),
            ),
        ],
      ),
    );
  }

  static AppColorTokens _tokensFromContext(BuildContext context) {
    return Theme.of(context).extension<AppColorTokens>()!;
  }
}

class _RailItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final int index;
  final int currentIndex;
  final AppColorTokens tokens;
  final ValueChanged<int> onTap;

  const _RailItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.tokens,
    required this.onTap,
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
          width: 56,
          height: 56,
          decoration: isActive
              ? neuDecoration(tokens: tokens, style: NeuStyle.inset, radius: 16)
              : null,
          child: Column(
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
                  fontSize: 9,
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
