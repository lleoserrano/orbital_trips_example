import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R32 popRoute at shell root shows Exit Orbital Trips dialog', (
    tester,
  ) async {
    var exited = false;
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/trips',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
        onExit: () async {
          exited = true;
        },
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Your trips'), findsOneWidget);

    Future<bool>? exitPopFuture;
    for (var attempt = 0; attempt < 5; attempt++) {
      if (find.text('Exit Orbital Trips?').evaluate().isNotEmpty) {
        break;
      }
      exitPopFuture = testDelegate(tester).popRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      if (find.text('Exit Orbital Trips?').evaluate().isNotEmpty) {
        break;
      }
      await exitPopFuture;
      exitPopFuture = null;
    }
    expect(find.text('Exit Orbital Trips?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await exitPopFuture!, isTrue);
    expect(exited, isFalse, reason: 'Cancel keeps the app open');
    expect(find.text('Your trips'), findsOneWidget);

    exitPopFuture = null;
    for (var attempt = 0; attempt < 5; attempt++) {
      if (find.text('Exit Orbital Trips?').evaluate().isNotEmpty) {
        break;
      }
      exitPopFuture = tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      if (find.text('Exit Orbital Trips?').evaluate().isNotEmpty) {
        break;
      }
      await exitPopFuture;
      exitPopFuture = null;
    }
    expect(find.text('Exit Orbital Trips?'), findsOneWidget);
    await tester.tap(find.text('Exit'));
    await tester.pumpAndSettle();
    expect(await exitPopFuture!, isTrue);
    expect(exited, isTrue, reason: 'Exit invokes the injected callback');
  });

  testWidgets('R32 popRoute on trip detail does not show exit dialog', (
    tester,
  ) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Vexley → Spires');
    final pop = testDelegate(tester).popRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(await pop, isTrue);
    expect(find.text('Exit Orbital Trips?'), findsNothing);
    expect(find.text('Your trips'), findsOneWidget);
  });
}
