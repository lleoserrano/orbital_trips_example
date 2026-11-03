import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/app_cupertino.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

Future<OrbitalRouter> _pump(WidgetTester tester, String uri) async {
  authSessionController.login();
  addTearDown(authSessionController.logout);
  final router = AppRouter.buildTripsRouter(initialUri: Uri.parse(uri));
  addTearDown(router.dispose);
  await tester.pumpWidget(MaterialApp.router(routerConfig: router));
  await _settle(tester);
  return router;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a system deep link opens the unknown-route page', (
    tester,
  ) async {
    await _pump(tester, '/app');
    await binding.handlePushRoute('/viagens');
    await _settle(tester);
    expect(find.text('Lost in transit'), findsOneWidget);
  });

  testWidgets('system back at the root asks before leaving', (tester) async {
    await _pump(tester, '/app');
    // Completes only when the dialog closes.
    unawaited(binding.handlePopRoute());
    await tester.pumpAndSettle();
    expect(find.text('Exit Orbital Trips?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Your trips'), findsOneWidget);
  });

  testWidgets('the bridge is on and reports the app id', (tester) async {
    await _pump(tester, '/app');
    expect(OrbitalDebugBridge.isEnabled, isTrue);
    expect(OrbitalDebugBridge.controller!.appId, isNotEmpty);
    expect(OrbitalDebugBridge.controller!.snapshot().health.errorCount, 0);
  });

  testWidgets('R28 the Cupertino host renders the same router', (tester) async {
    AppRouter.disposeTripsRouter();
    addTearDown(AppRouter.disposeTripsRouter);
    await tester.pumpWidget(const OrbitalTripsCupertinoApp());
    await tester.pump();
    expect(find.byType(CupertinoApp), findsOneWidget);
    await _settle(tester);
    expect(find.text('Every leg of the trip, in one place.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
