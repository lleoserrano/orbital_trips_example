import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/navigation/app_exit_coordinator.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/toast/trips_toast_controller.dart';
import 'package:orbital_trips_example/src/application/toast/trips_toast_host.dart';

/// Pumps [AppRouter.buildTripsRouter] with production module wiring (not
/// [testApp]).
Future<OrbitalRouter> pumpProductionTripsRouter(
  WidgetTester tester, {
  required Uri initialUri,
  bool includeLab = false,
  AppExitCallback? onAppExit,
  Future<bool> Function()? onPopRoute,
  bool Function()? canHandlePopRoute,
}) async {
  authSessionController.login();
  addTearDown(authSessionController.logout);

  final router = AppRouter.buildTripsRouter(
    includeLab: includeLab,
    enableDevtoolsBridge: false,
    initialUri: initialUri,
    onPopRoute: onPopRoute,
    canHandlePopRoute: canHandlePopRoute,
    onAppExit: onAppExit,
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      builder: (context, child) => Stack(
        children: [
          child!,
          TripsToastOverlay(controller: tripsToastController),
        ],
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
  return router;
}

OrbitalRouterDelegate productionDelegate(OrbitalRouter router) =>
    router.routerDelegate;
