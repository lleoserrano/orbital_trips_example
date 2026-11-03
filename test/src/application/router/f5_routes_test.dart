import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/config/app_config_repository.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_startup_options.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/explore/presentation/explore_page.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/production_trips_router.dart';
import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R29 unknown URI /viagens shows Lost in transit', (tester) async {
    await pumpProductionTripsRouter(tester, initialUri: Uri.parse('/viagens'));
    expect(find.text('Lost in transit'), findsOneWidget);
  });

  testWidgets('R30 failStartup on /splash shows startup error with retry', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [splashModule, onboardingModule, authModule],
        initialUri: '/splash?failStartup=1',
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    expect(find.textContaining('Startup configuration failed'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('preview build · sample data'), findsOneWidget);
  });

  testWidgets(
    'R30 /splash?failStartup=1 sets the router-scoped options read by '
    'AppConfigRepository',
    (tester) async {
      await pumpProductionTripsRouter(
        tester,
        initialUri: Uri.parse('/splash?failStartup=1'),
      );
      expect(find.text('Try again'), findsOneWidget);

      final scope = tester.element(find.text('Try again')).orbitalScope;
      expect(
        scope.get<SplashStartupOptions>().failStartup,
        isTrue,
        reason:
            'middleware must mutate router-scoped SplashStartupOptions, '
            'not a detached instance',
      );

      final fetchFuture = scope.get<AppConfigRepository>().fetch();
      final fetchExpectation = expectLater(
        fetchFuture,
        throwsA(isA<StateError>()),
        reason:
            'AppConfigRepository must use the same scoped SplashStartupOptions '
            'as splash middleware',
      );
      await tester.pump(const Duration(seconds: 2));
      await fetchExpectation;

      await tester.tap(find.text('Try again'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('preview build · sample data'), findsOneWidget);
    },
  );

  testWidgets(
    'R30 two AppRouter.buildTripsRouter instances do not share failStartup state',
    (tester) async {
      final routerA = AppRouter.buildTripsRouter(
        enableDevtoolsBridge: false,
        initialUri: Uri.parse('/splash?failStartup=1'),
      );
      addTearDown(routerA.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: routerA));
      await pumpRouteSettled(tester);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Startup configuration failed'),
        findsOneWidget,
      );

      final routerB = AppRouter.buildTripsRouter(
        enableDevtoolsBridge: false,
        initialUri: Uri.parse('/splash'),
      );
      addTearDown(routerB.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: routerB));
      await pumpRouteSettled(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.text('preview build · sample data'),
        findsOneWidget,
        reason:
            'R30 failStartup must be scoped per router; router B must not '
            'inherit router A flag',
      );
    },
  );

  testWidgets('R31 /explore/offline-map shows No connection toast and logs '
      'trip_sync_failure', (tester) async {
    final log = OrbitalEventLog();
    tripsLogger.addEventListener(log.events.add);
    addTearDown(() => tripsLogger.removeEventListener(log.events.add));
    final router = await pumpProductionTripsRouter(
      tester,
      initialUri: Uri.parse('/trips'),
    );
    final delegate = productionDelegate(router);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final before = delegate.debugSnapshot().currentUri;
    await navigateAndSettle(
      tester,
      () => delegate.pushNamed('/explore/offline-map'),
    );
    expect(find.text('No connection'), findsOneWidget);
    expect(
      delegate.debugSnapshot().currentUri,
      before,
      reason: 'R31 middleware must block offline-map navigation',
    );
    expect(
      delegate.debugSnapshot().currentUri.toString(),
      isNot(contains('offline-map')),
      reason: 'R31 blocked navigation must not land on offline-map',
    );
    expect(
      find.descendant(
        of: find.byType(Center),
        matching: find.text('Offline map'),
      ),
      findsNothing,
      reason: 'R31 offline-map page must not be shown when middleware blocks',
    );
    expect(
      log.named('trip_sync_failure'),
      isNotEmpty,
      reason: 'middleware must log trip_sync_failure',
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('R04 profile settings lists notifications and privacy routes', (
    tester,
  ) async {
    await pumpSignedInTripsShell(tester);
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushNamed('/profile/settings'),
    );
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Privacy & logging'), findsOneWidget);

    await tester.tap(find.text('Privacy & logging'));
    await tester.pumpAndSettle();
    expect(find.text('Log level preset'), findsOneWidget);
  });

  testWidgets('R31 explore page Offline map control hits blocked route', (
    tester,
  ) async {
    final log = OrbitalEventLog();
    tripsLogger.addEventListener(log.events.add);
    addTearDown(() => tripsLogger.removeEventListener(log.events.add));
    final router = await pumpProductionTripsRouter(
      tester,
      initialUri: Uri.parse('/trips'),
    );
    final delegate = productionDelegate(router);
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
    final before = delegate.debugSnapshot().currentUri;
    await tester.tap(find.text('Offline map'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('No connection'), findsOneWidget);
    expect(
      delegate.debugSnapshot().currentUri,
      before,
      reason: 'R31 middleware must block offline-map navigation',
    );
    expect(
      find.text('Explore'),
      findsOneWidget,
      reason: 'traveler stays on Explore when offline map is blocked',
    );
    expect(
      find.descendant(
        of: find.byType(Center),
        matching: find.text('Offline map'),
      ),
      findsNothing,
      reason: 'R31 offline-map page must not be shown when middleware blocks',
    );
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('R31 exploreOfflineMapBuild route renders offline placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [
          authModule,
          OrbitalModule(
            path: '/explore',
            routes: [
              OrbitalPageRoute(
                path: '/offline-map',
                builder: exploreOfflineMapBuild,
              ),
            ],
          ),
        ],
        initialUri: '/explore/offline-map',
        session: AuthSessionController()..login(),
      ),
    );
    await pumpRouteSettled(tester);
    expect(find.text('Offline map'), findsOneWidget);
  });
}
