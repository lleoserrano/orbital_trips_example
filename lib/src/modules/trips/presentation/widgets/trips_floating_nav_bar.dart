import 'package:flutter/material.dart';

import '../../../../application/theme/app_spacing.dart';

/// Floating pill navigation bar shown at the bottom of the shell.
///
/// Trips, Explore, Bookings and Profile are shell branches — tapping them
/// switches the active tab, and [activeIndex] highlights whichever branch is
/// current.
class TripsFloatingNavBar extends StatelessWidget {
  const TripsFloatingNavBar({
    super.key,
    required this.activeIndex,
    required this.onTripsPressed,
    required this.onExplorePressed,
    required this.onBookingsPressed,
    required this.onProfilePressed,
  });

  final int activeIndex;
  final VoidCallback onTripsPressed;
  final VoidCallback onExplorePressed;
  final VoidCallback onBookingsPressed;
  final VoidCallback onProfilePressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final activeColor = colorScheme.onSurface;
    final idleColor = colorScheme.onSurfaceVariant;

    return Material(
      elevation: 2,
      color: colorScheme.surface,
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xxs,
          children: [
            _TabIconButton(
              tooltip: 'Trips',
              selected: activeIndex == 0,
              onPressed: onTripsPressed,
              idleIcon: Icons.luggage_outlined,
              activeIcon: Icons.luggage,
              activeColor: activeColor,
              idleColor: idleColor,
            ),
            _TabIconButton(
              tooltip: 'Explore',
              selected: activeIndex == 1,
              onPressed: onExplorePressed,
              idleIcon: Icons.explore_outlined,
              activeIcon: Icons.explore,
              activeColor: activeColor,
              idleColor: idleColor,
            ),
            _TabIconButton(
              tooltip: 'Bookings',
              selected: activeIndex == 2,
              onPressed: onBookingsPressed,
              idleIcon: Icons.confirmation_number_outlined,
              activeIcon: Icons.confirmation_number,
              activeColor: activeColor,
              idleColor: idleColor,
            ),
            _TabIconButton(
              tooltip: 'Profile',
              selected: activeIndex == 3,
              onPressed: onProfilePressed,
              idleIcon: Icons.person_outline_rounded,
              activeIcon: Icons.person_rounded,
              activeColor: activeColor,
              idleColor: idleColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _TabIconButton extends StatelessWidget {
  const _TabIconButton({
    required this.tooltip,
    required this.selected,
    required this.onPressed,
    required this.idleIcon,
    required this.activeIcon,
    required this.activeColor,
    required this.idleColor,
  });

  final String tooltip;
  final bool selected;
  final VoidCallback onPressed;
  final IconData idleIcon;
  final IconData activeIcon;
  final Color activeColor;
  final Color idleColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: tooltip,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(
          selected ? activeIcon : idleIcon,
          color: selected ? activeColor : idleColor,
        ),
      ),
    );
  }
}
