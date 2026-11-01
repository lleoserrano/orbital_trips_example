// ignore_for_file: experimental_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orbital/orbital.dart';

import '../../../application/auth/app_shell_controller.dart';
import '../../../application/theme/app_spacing.dart';
import '../../../application/widgets/bottom_navigation_reselect.dart';
import 'widgets/shell_switch_error_banner.dart';
import 'widgets/trips_floating_nav_bar.dart';

Widget tripsShellBuild(BuildContext context, OrbitalShellState shell) {
  return _TripsShellPage(
    shell: shell,
    shellController: context.getOrbital<AppShellController>()..attach(shell),
  );
}

class _TripsShellPage extends StatefulWidget {
  const _TripsShellPage({required this.shell, required this.shellController});

  final OrbitalShellState shell;
  final AppShellController shellController;

  @override
  State<_TripsShellPage> createState() => _TripsShellPageState();
}

class _TripsShellPageState extends State<_TripsShellPage> {
  /// The switch error the traveler dismissed; a newer error shows again.
  Object? _dismissedSwitchError;

  @override
  void dispose() {
    widget.shellController.detach();
    super.dispose();
  }

  void _onBranchPressed(int index) {
    unawaited(HapticFeedback.lightImpact());
    final shell = widget.shell;
    if (index == shell.activeIndex) {
      // Reselect of the active branch: scroll it back to the top, matching
      // native bottom-nav muscle memory. Every trips tab is a list, so each
      // branch has a controller; unknown indexes are a no-op.
      final controller = switch (index) {
        0 => BottomNavigationReselect.tripsScrollController,
        1 => BottomNavigationReselect.exploreScrollController,
        2 => BottomNavigationReselect.bookingsScrollController,
        3 => BottomNavigationReselect.profileScrollController,
        _ => null,
      };
      if (controller != null) {
        BottomNavigationReselect.scrollToTop(controller);
      }
      return;
    }
    shell.switchBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final switchError = shell.switchError;
    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (switchError != null &&
                !identical(switchError, _dismissedSwitchError))
              ShellSwitchErrorBanner(
                onDismiss: () =>
                    setState(() => _dismissedSwitchError = switchError),
              ),
            Expanded(child: OrbitalShellBranchStack(controller: shell)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TripsFloatingNavBar(
              activeIndex: shell.activeIndex,
              onTripsPressed: () => _onBranchPressed(0),
              onExplorePressed: () => _onBranchPressed(1),
              onBookingsPressed: () => _onBranchPressed(2),
              onProfilePressed: () => _onBranchPressed(3),
            ),
          ],
        ),
      ),
    );
  }
}
