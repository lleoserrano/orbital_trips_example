import 'package:flutter/material.dart';

import 'application/auth/app_shell_controller.dart';
import 'application/router/app_router.dart';
import 'application/session/app_session_timeout_handler.dart';
import 'application/session/session_timeout_controller.dart';
import 'application/theme/app_theme.dart';
import 'application/toast/trips_toast_controller.dart';
import 'application/toast/trips_toast_host.dart';
import 'application/ui/ui_blocker_controller.dart';
import 'application/ui/ui_blocker_overlay.dart';
import 'application/widgets/app_text_scale_shell.dart';

class OrbitalTripsApp extends StatefulWidget {
  const OrbitalTripsApp({super.key});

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

  @override
  void dispose() {
    sessionTimeoutController.dispose();
    AppRouter.disposeTripsRouter();
    super.dispose();
  }

  /// Runs after [SessionTimeoutController] has already closed the session:
  /// tears down the shell branches (their scopes belong to the signed-in
  /// traveler), lands on `/auth` and says why.
  Future<void> _handleSessionTimeout() =>
      handleOrbitalSessionTimeout(messengerKey: _messengerKey);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Orbital Trips',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      scaffoldMessengerKey: _messengerKey,
      routerConfig: AppRouter.tripsRouter,
      builder: (context, child) => AppTextScaleShell(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          // Any touch counts as activity and restarts the inactivity timer.
          onPointerDown: (_) => sessionTimeoutController.registerInteraction(),
          child: Stack(
            children: [
              child!,
              TripsToastOverlay(controller: tripsToastController),
              UiBlockerOverlay(controller: uiBlocker),
            ],
          ),
        ),
      ),
    );
  }
}
