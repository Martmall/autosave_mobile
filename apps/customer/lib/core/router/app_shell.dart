import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/design_tokens.dart';
import 'app_router.dart';

/// Shell with a floating pill-shaped bottom nav.
///
/// Four destinations:
///   Home    — discovery (browse cars)
///   Explore — search + filters (list view of cars)
///   Trips   — current + past bookings (replaces old "Bookings")
///   Profile — account
///
/// Design choices:
///   - The pill floats above content with a transparent gutter around it.
///   - The active tab shows its label inline; inactive tabs are icon-only.
///     This saves width and lets the active tab "breathe" visibly.
///   - The pill surface uses `surfaceInverted` so it stays high-contrast
///     in both light and dark modes (dark pill on light bg, light pill on
///     dark bg — the reference mockup made this call and it's correct).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final currentIndex = switch (location) {
      Routes.home => 0,
      Routes.explore => 1,
      Routes.bookings => 2,
      Routes.profile => 3,
      _ => 0,
    };

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: _FloatingPillNav(
        currentIndex: currentIndex,
        onTap: (i) {
          switch (i) {
            case 0: context.go(Routes.home);
            case 1: context.go(Routes.explore);
            case 2: context.go(Routes.bookings);
            case 3: context.go(Routes.profile);
          }
        },
      ),
    );
  }
}

class _FloatingPillNav extends StatelessWidget {
  const _FloatingPillNav({required this.currentIndex, required this.onTap});
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: s.surfaceInverted,
            borderRadius: AppRadius.pillAll,
            boxShadow: AppElevation.floating(context),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                active: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.search_rounded,
                label: 'Explore',
                active: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.receipt_long_rounded,
                label: 'Trips',
                active: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                active: currentIndex == 3,
                onTap: () => onTap(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = AppColors.of(context);
    // When the pill is dark (light mode), icons are white.
    // When the pill is light (dark mode), icons are dark.
    final iconColor = s.textInverted;
    final activeColor = s.surfaceInverted; // opposite of pill bg

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.pillAll,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: active ? 18 : 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: active ? s.textInverted.withOpacity(0.12) : Colors.transparent,
          borderRadius: AppRadius.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 22),
            if (active) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: iconColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
