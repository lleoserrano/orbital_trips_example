import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/application/logging/orbital_devtools_bootstrap.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

void main() {
  test(
    'C26 main bootstrap enables DevTools with maxEventHistory 500 before router',
    () {
      TestWidgetsFlutterBinding.ensureInitialized();
      OrbitalDebugBridge.resetForTesting();
      final handle = configureOrbitalDevtools();
      addTearDown(() {
        handle.dispose();
        OrbitalDebugBridge.resetForTesting();
      });

      expect(OrbitalDebugBridge.controller!.options.maxEventHistory, 500);
      expect(OrbitalDebugBridge.isEnabled, isTrue);

      AppRouter.disposeTripsRouter();
      final router = AppRouter.buildTripsRouter();
      addTearDown(() {
        router.dispose();
        AppRouter.disposeTripsRouter();
      });
      expect(OrbitalDebugBridge.controller!.options.maxEventHistory, 500);
    },
  );

  test('configureOrbitalDevtools caps event history at 500', () {
    final handle = configureOrbitalDevtools();
    addTearDown(handle.dispose);

    for (var i = 0; i < 501; i++) {
      tripsLogger.logRouteNavigation(path: '/event-$i');
      tripsLogger.logRouteNavigationEnd(path: '/event-$i');
    }

    final controller = OrbitalDebugBridge.controller;
    expect(controller, isNotNull);
    expect(controller!.snapshot().appId, AppRouter.devtoolsAppId);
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
