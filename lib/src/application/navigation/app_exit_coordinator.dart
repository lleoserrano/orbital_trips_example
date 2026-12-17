import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../router/app_router.dart';

typedef AppExitCallback = Future<void> Function();

/// Handles the Android system back when the traveler is at the shell root.
///
/// Back policy (P-4): while [confirmExit] answers `true` (the default) the
/// router claims back at `initialUri`, so Android routes it to the exit
/// dialog. When it answers `false` the router reports that it does not handle
/// back, so Android plays the predictive back-to-home animation and closes
/// the app itself.
final class AppExitCoordinator {
  AppExitCoordinator({
    GlobalKey<NavigatorState>? navigatorKey,
    AppExitCallback? onExit,
    bool Function()? confirmExit,
  }) : _navigatorKey = navigatorKey ?? AppRouter.navigatorKey,
       _onExit = onExit ?? _defaultExit,
       _confirmExit = confirmExit ?? _alwaysConfirm;

  final GlobalKey<NavigatorState> _navigatorKey;
  final AppExitCallback _onExit;
  final bool Function() _confirmExit;

  static Future<void> _defaultExit() => SystemNavigator.pop();

  static bool _alwaysConfirm() => true;

  /// Wired as [OrbitalRouter.canHandlePopRoute]: whether [handleRootPop]
  /// would show the exit dialog. Must answer synchronously.
  bool canHandleRootPop() => _confirmExit();

  /// Called from [OrbitalRouter.onPopRoute] when the host stack cannot pop.
  ///
  /// Returns `false` without a dialog when exit confirmation is off, so a
  /// back that still reaches it is left to the platform.
  Future<bool> handleRootPop() async {
    if (!_confirmExit()) {
      return false;
    }
    final state = _navigatorKey.currentState;
    if (state == null) {
      return false;
    }
    final context = state.context;
    if (!context.mounted) {
      return false;
    }
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exit Orbital Trips?'),
        content: const Text('Your sample trips stay saved for the next visit.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    if (leave == true) {
      await _onExit();
    }
    return true;
  }
}

final appExitCoordinator = AppExitCoordinator();
