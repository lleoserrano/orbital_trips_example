import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/app_cupertino.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';

import 'helpers/test_router.dart';

void main() {
  testWidgets('R28 Cupertino wires the shared session timeout handler', (
    tester,
  ) async {
    AppRouter.disposeTripsRouter();
    addTearDown(() {
      sessionTimeoutController.dispose();
      AppRouter.disposeTripsRouter();
    });
    await tester.pumpWidget(const OrbitalTripsCupertinoApp());
    await pumpRouteSettled(tester);
    sessionTimeoutController.onSessionTimeout();
    await tester.pumpAndSettle();
  });

  testWidgets('R28 Cupertino entrypoint shows the same splash loading tree', (
    tester,
  ) async {
    AppRouter.disposeTripsRouter();
    addTearDown(AppRouter.disposeTripsRouter);

    await tester.pumpWidget(const OrbitalTripsCupertinoApp());
    await pumpRouteSettled(tester);
    expect(find.byType(CupertinoApp), findsOneWidget);
    expect(
      find.bySemanticsLabel('Preparing your trips'),
      findsOneWidget,
      reason: 'Cupertino host uses the same Orbital router modules',
    );
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpWidget(const SizedBox.shrink());
    AppRouter.disposeTripsRouter();
    await tester.pump();
  });
}
