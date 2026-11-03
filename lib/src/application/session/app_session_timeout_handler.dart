import 'package:flutter/material.dart';

import '../auth/app_shell_controller.dart';
import '../router/app_router.dart';
import '../ui/ui_blocker_controller.dart';

/// Shared session-timeout teardown for Material and Cupertino entrypoints.
Future<void> handleOrbitalSessionTimeout({
  GlobalKey<ScaffoldMessengerState>? messengerKey,
}) async {
  uiBlocker.show();
  try {
    final shell = appShellController.currentShell;
    if (shell != null) {
      await shell.disposeBranches();
    }
    await AppRouter.tripsRouter.routerDelegate.pushNamedAndRemoveAll('/auth');
    messengerKey?.currentState?.showSnackBar(
      const SnackBar(content: Text('Signed out after a period of inactivity.')),
    );
  } finally {
    uiBlocker.hide();
  }
}
