import 'package:flutter/material.dart';

/// Bottom navigation for the four shell branches, in branch order:
/// Trips, Explore, Bookings, Profile. Every destination is a branch, so
/// [selectedIndex] always maps 1:1 to `OrbitalShellState.activeIndex`.
///
/// Material 3 `NavigationBar` gives each destination a visible label, a
/// tooltip, a 48dp+ target and selected-state semantics out of the box.
class TripsNavigationBar extends StatelessWidget {
  const TripsNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.luggage_outlined),
          selectedIcon: Icon(Icons.luggage),
          label: 'Trips',
        ),
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore),
          label: 'Explore',
        ),
        NavigationDestination(
          icon: Icon(Icons.confirmation_number_outlined),
          selectedIcon: Icon(Icons.confirmation_number),
          label: 'Bookings',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ],
    );
  }
}
