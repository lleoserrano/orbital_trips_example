import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

void main() {
  test('enableOrbitalDevtools honours maxEventHistory: 500', () {
    final logger = OrbitalLogger(
      config: const OrbitalLoggerConfig.verbose(colored: false),
    );
    final handle = enableOrbitalDevtools(
      logger: logger,
      appId: 'Orbital Trips',
      options: const OrbitalDebugOptions(maxEventHistory: 500),
    );
    addTearDown(handle.dispose);

    for (var i = 0; i < 501; i++) {
      logger.logScopeCreated('scope-$i');
    }

    final controller = OrbitalDebugBridge.controller;
    expect(controller, isNotNull);
    expect(controller!.snapshot().appId, 'Orbital Trips');
    expect(controller.snapshot().recentEvents, hasLength(500));
  });

  test(
    'buildTripsRouter production defaults wire DevTools app id ORB-15 R41',
    () {
      TestWidgetsFlutterBinding.ensureInitialized();
      expect(AppRouter.devtoolsAppId, 'Orbital Trips');
      expect(OrbitalDebugBridge.isEnabled, isFalse);

      final router = AppRouter.buildTripsRouter();
      addTearDown(router.dispose);

      expect(router.routerDelegate, isA<OrbitalRouterDelegate>());
      expect(OrbitalDebugBridge.isEnabled, isTrue);
      expect(
        OrbitalDebugBridge.controller!.snapshot().appId,
        AppRouter.devtoolsAppId,
      );
    },
  );

  test(
    'buildTripsRouter(enableDevtoolsBridge: false) opts out of the bridge',
    () {
      TestWidgetsFlutterBinding.ensureInitialized();
      expect(OrbitalDebugBridge.isEnabled, isFalse);

      final router = AppRouter.buildTripsRouter(enableDevtoolsBridge: false);
      addTearDown(router.dispose);

      expect(router.routerDelegate, isA<OrbitalRouterDelegate>());
      expect(OrbitalDebugBridge.isEnabled, isFalse);
    },
  );
}
