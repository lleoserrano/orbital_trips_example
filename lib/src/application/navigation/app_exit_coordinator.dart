import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../router/app_router.dart';

typedef AppExitCallback = Future<void> Function();

/// Handles the Android system back when the traveler is at the shell root.
final class AppExitCoordinator {
  AppExitCoordinator({
    GlobalKey<NavigatorState>? navigatorKey,
    AppExitCallback? onExit,
  }) : _navigatorKey = navigatorKey ?? AppRouter.navigatorKey,
       _onExit = onExit ?? _defaultExit;

  final GlobalKey<NavigatorState> _navigatorKey;
  final AppExitCallback _onExit;

  static Future<void> _defaultExit() => SystemNavigator.pop();

  /// Called from [OrbitalRouter.onPopRoute] when the host stack cannot pop.
  Future<bool> handleRootPop() async {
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
