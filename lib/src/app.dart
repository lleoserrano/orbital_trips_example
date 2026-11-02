import 'package:flutter/material.dart';

import 'application/auth/app_shell_controller.dart';
import 'application/router/app_router.dart';
import 'application/session/session_timeout_controller.dart';
import 'application/theme/app_theme.dart';
import 'application/ui/ui_blocker_controller.dart';
import 'application/ui/ui_blocker_overlay.dart';

class OrbitalTripsApp extends StatefulWidget {
  // Every call site is `const`, so the constructor is canonicalized at
  // compile time and never runs; the VM reports the line as unhit.
  const OrbitalTripsApp({super.key}); // coverage:ignore-line

  @override
  State<OrbitalTripsApp> createState() => _OrbitalTripsAppState();
}

class _OrbitalTripsAppState extends State<OrbitalTripsApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    sessionTimeoutController.onSessionTimeout = _handleSessionTimeout;
    sessionTimeoutController.attach();
  }

  /// Runs after [SessionTimeoutController] has already closed the session:
  /// tears down the shell branches (their scopes belong to the signed-in
  /// traveler), lands on `/auth` and says why.
  Future<void> _handleSessionTimeout() async {
    uiBlocker.show();
    try {
      final shell = appShellController.currentShell;
      if (shell != null) {
        await shell.disposeBranches();
      }
      await AppRouter.tripsRouter.routerDelegate.pushNamedAndRemoveAll('/auth');
      _messengerKey.currentState?.showSnackBar(
        const SnackBar(
          content: Text('Signed out after a period of inactivity.'),
        ),
      );
    } finally {
      uiBlocker.hide();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Orbital Trips',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      scaffoldMessengerKey: _messengerKey,
      routerConfig: AppRouter.tripsRouter,
      builder: (context, child) => Listener(
        behavior: HitTestBehavior.translucent,
        // Any touch counts as activity and restarts the inactivity timer.
        onPointerDown: (_) => sessionTimeoutController.registerInteraction(),
        child: Stack(
          children: [
            child!,
            UiBlockerOverlay(controller: uiBlocker),
          ],
        ),
      ),
    );
  }
}
