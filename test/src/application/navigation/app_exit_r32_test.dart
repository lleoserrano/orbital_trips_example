import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

import '../../../helpers/production_trips_router.dart';
import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R32 popRoute at shell root shows Exit Orbital Trips dialog', (
    tester,
  ) async {
    var exited = false;
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = await pumpProductionTripsRouter(
      tester,
      initialUri: Uri.parse('/trips'),
      onAppExit: () async {
        exited = true;
      },
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Your trips'), findsOneWidget);

    Future<bool>? exitPopFuture;
    for (var attempt = 0; attempt < 5; attempt++) {
      if (find.text('Exit Orbital Trips?').evaluate().isNotEmpty) {
        break;
      }
      exitPopFuture = productionDelegate(router).popRoute();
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
    expect(exited, isFalse, reason: 'Cancel must not exit the app');
    expect(await exitPopFuture!, isTrue);
    expect(find.text('Your trips'), findsOneWidget);
  });

  testWidgets('R32 Exit confirms and invokes injected onAppExit callback', (
    tester,
  ) async {
    var exited = false;
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final router = await pumpProductionTripsRouter(
      tester,
      initialUri: Uri.parse('/trips'),
      onAppExit: () async {
        exited = true;
      },
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Your trips'), findsOneWidget);

    Future<bool>? exitPopFuture;
    for (var attempt = 0; attempt < 5; attempt++) {
      if (find.text('Exit Orbital Trips?').evaluate().isNotEmpty) {
        break;
      }
      exitPopFuture = productionDelegate(router).popRoute();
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
    expect(exited, isTrue, reason: 'Exit invokes the injected callback');
    expect(await exitPopFuture!, isTrue);
  });

  testWidgets('R32 popRoute on trip detail does not show exit dialog', (
    tester,
  ) async {
    await pumpProductionTripsRouter(tester, initialUri: Uri.parse('/trips'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await openTripFromList(tester, 'Vexley → Spires');
    final router =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
            as OrbitalRouter;
    final pop = productionDelegate(router).popRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(await pop, isTrue);
    expect(find.text('Exit Orbital Trips?'), findsNothing);
    expect(find.text('Your trips'), findsOneWidget);
  });
}
