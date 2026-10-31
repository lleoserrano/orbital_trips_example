import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/auditing_scope_factory.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

const _expectedDisposeTimeout = Duration(seconds: 3);

void main() {
  test('buildTripsRouter wires tripsOrbitalScopeFactory into the engine', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final router = AppRouter.buildTripsRouter(enableDevtoolsBridge: false);
    addTearDown(router.dispose);

    expect(
      router.routerDelegate.engine.scopeFactory,
      same(AppRouter.tripsOrbitalScopeFactory),
    );
  });

  testWidgets('scopes created during navigation use the 3s dispose timeout', (
    tester,
  ) async {
    final router = AppRouter.buildTripsRouter(enableDevtoolsBridge: false);
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    final scope = tester
        .element(find.text('Every leg of the trip, in one place.'))
        .orbitalScope;
    expect(
      innerOrbitalContainer(scope).disposeTimeout,
      _expectedDisposeTimeout,
    );
  });

  test(
    'tripsOrbitalScopeFactory createRoot applies the 3s dispose timeout',
    () {
      final scope = AppRouter.tripsOrbitalScopeFactory.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      addTearDown(() async => scope.dispose());

      expect(
        innerOrbitalContainer(scope).disposeTimeout,
        _expectedDisposeTimeout,
      );
    },
  );
}
