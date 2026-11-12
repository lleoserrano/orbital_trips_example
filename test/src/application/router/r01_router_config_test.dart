import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

import '../../../helpers/production_trips_router.dart';

void main() {
  test('R01 buildTripsRouter is a RouterConfig with production wiring', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    AppRouter.disposeTripsRouter();
    final router = AppRouter.buildTripsRouter(enableDevtoolsBridge: false);
    addTearDown(() {
      router.dispose();
      AppRouter.disposeTripsRouter();
    });

    expect(router, isA<RouterConfig<Object?>>());
    expect(router.routerDelegate.navigatorKey, same(AppRouter.navigatorKey));
    expect(
      router.routerDelegate.engine.scopeFactory,
      same(AppRouter.tripsOrbitalScopeFactory),
    );
    expect(router.routerDelegate.engine.logger, same(tripsLogger));
  });

  testWidgets('R01 MaterialApp.router mounts production tripsRouter', (
    tester,
  ) async {
    final router = AppRouter.buildTripsRouter(
      enableDevtoolsBridge: false,
      initialUri: Uri.parse('/onboarding'),
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.routerConfig, same(router));
  });

  testWidgets('R01 Lab mini-router page drives a nested OrbitalRouter', (
    tester,
  ) async {
    await pumpProductionTripsRouter(
      tester,
      initialUri: Uri.parse('/lab/mini-router'),
      includeLab: true,
    );
    await tester.tap(find.text('Open raw loading'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Raw loading finished'), findsNothing);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Raw loading finished'), findsOneWidget);
  });
}
