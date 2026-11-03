import 'package:flutter/cupertino.dart';

import 'application/auth/app_shell_controller.dart';
import 'application/router/app_router.dart';
import 'application/session/app_session_timeout_handler.dart';
import 'application/session/session_timeout_controller.dart';
import 'application/toast/trips_toast_controller.dart';
import 'application/toast/trips_toast_host.dart';
import 'application/ui/ui_blocker_controller.dart';
import 'application/ui/ui_blocker_overlay.dart';
import 'application/widgets/app_text_scale_shell.dart';

/// Cupertino host for the same Orbital router tree (R28).
class OrbitalTripsCupertinoApp extends StatefulWidget {
  const OrbitalTripsCupertinoApp({super.key});

  @override
  State<OrbitalTripsCupertinoApp> createState() =>
      _OrbitalTripsCupertinoAppState();
}

class _OrbitalTripsCupertinoAppState extends State<OrbitalTripsCupertinoApp> {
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

  Future<void> _handleSessionTimeout() => handleOrbitalSessionTimeout();

  @override
  Widget build(BuildContext context) {
    return CupertinoApp.router(
      title: 'Orbital Trips',
      theme: const CupertinoThemeData(
        primaryColor: Color(0xFF0B4F5C),
        brightness: Brightness.light,
      ),
      routerConfig: AppRouter.tripsRouter,
      builder: (context, child) => AppTextScaleShell(
        child: Listener(
          behavior: HitTestBehavior.translucent,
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
