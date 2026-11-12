// ignore_for_file: experimental_member_use

import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/bookings/bookings_module.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/modules/explore/explore_module.dart';
import 'package:orbital_trips_example/src/modules/explore/presentation/controller/explore_controller.dart';
import 'package:orbital_trips_example/src/modules/lab/lab_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

final _productionModules = <OrbitalModule>[
  splashModule,
  onboardingModule,
  authModule,
  tripsShellModule,
  bookingModule,
  ticketsModule,
  premiumModule,
  labModule,
];

void main() {
  test('R02 every production module declares a path and routes', () {
    for (final module in _productionModules) {
      expect(module.path, isNotEmpty, reason: '${module.path} path');
      expect(module.routes, isNotEmpty, reason: '${module.path} routes');
    }
    for (final branch
        in (tripsShellModule.routes.single as OrbitalShellRoute).branches) {
      expect(branch.path, isNotEmpty);
      expect(branch.routes, isNotEmpty);
    }
    expect(exploreModule.path, '/explore');
    expect(bookingsModule.path, '/bookings');
  });

  test('R02 module bindings and middlewares match app declarations', () {
    expect(bookingModule.bindings, isNotEmpty);
    expect(bookingsModule.bindings, isNotEmpty);
    expect(bookingsModule.middlewares, isNotEmpty);
    expect(
      bookingsModule.bindings
          .where((binding) => binding.dependsOn.isNotEmpty)
          .length,
      greaterThan(0),
    );
    final offlineRoute = exploreModule.routes
        .whereType<OrbitalPageRoute>()
        .firstWhere((route) => route.path == '/offline-map');
    expect(offlineRoute.middlewares, isNotEmpty);
    expect(premiumModule.middlewares, isNotEmpty);
    final exploreRoot = exploreModule.routes
        .whereType<OrbitalPageRoute>()
        .first;
    expect(exploreRoot.path, '/');
    expect(
      exploreRoot.bindings
          .where((binding) => binding.valueType == ExploreController)
          .length,
      1,
    );
  });

  test(
    'R02 buildTripsRouter routing config reuses production module instances',
    () {
      TestWidgetsFlutterBinding.ensureInitialized();
      final router = AppRouter.buildTripsRouter(
        enableDevtoolsBridge: false,
        initialUri: Uri.parse('/onboarding'),
      );
      addTearDown(router.dispose);
      final configModules = router.routingConfig.modules;
      for (final module in _productionModules) {
        expect(
          configModules
              .where((candidate) => candidate.path == module.path)
              .single,
          same(module),
        );
      }
    },
  );
}
