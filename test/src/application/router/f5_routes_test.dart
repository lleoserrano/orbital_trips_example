import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';
import 'package:orbital_trips_example/src/modules/explore/presentation/explore_page.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R29 unknown URI /viagens shows Lost in transit', (tester) async {
    await tester.pumpWidget(
      testApp(modules: [authModule, tripsShellModule], initialUri: '/viagens'),
    );
    await tester.pumpAndSettle();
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

  testWidgets('R31 /explore/offline-map shows No connection toast and logs '
      'trip_sync_failure', (tester) async {
    final log = OrbitalEventLog();
    tripsLogger.addEventListener(log.events.add);
    addTearDown(() => tripsLogger.removeEventListener(log.events.add));
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/trips',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushNamed('/explore/offline-map'),
    );
    expect(find.text('No connection'), findsOneWidget);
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
    await pumpSignedInTripsShell(tester);
    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offline map'));
    await tester.pump();
    expect(find.text('No connection'), findsOneWidget);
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
