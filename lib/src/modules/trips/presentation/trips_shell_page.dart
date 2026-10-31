// ignore_for_file: experimental_member_use
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:orbital/orbital.dart';

import '../../../application/auth/app_shell_controller.dart';
import 'widgets/trips_navigation_bar.dart';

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
  @override
  void dispose() {
    widget.shellController.detach();
    super.dispose();
  }

  void _onBranchSelected(int index) {
    unawaited(HapticFeedback.selectionClick());
    final shell = widget.shell;
    // Reselecting the active tab pops its stack back to the tab root,
    // matching native bottom-navigation muscle memory.
    shell.switchBranch(index, resetToRoot: index == shell.activeIndex);
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return Scaffold(
      body: OrbitalShellBranchStack(controller: shell),
      bottomNavigationBar: TripsNavigationBar(
        selectedIndex: shell.activeIndex,
        onDestinationSelected: _onBranchSelected,
      ),
    );
  }
}
