import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/log_in.dart';
import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';

/// `(event, middleware)` for every middleware event, oldest first.
List<(String, Object?)> _middlewareTrail(OrbitalEventLog log) => [
  for (final event in log.events)
    if (event.domain == OrbitalLogDomain.middleware &&
        event.details.containsKey('middleware'))
      (event.name, event.details['middleware']),
];

void main() {
  testWidgets('a signed-in ticket link runs the shell guard first, then the '
      "Bookings sync middleware, and both continue (R15)", (tester) async {
    final log = OrbitalEventLog();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/bookings/OB-QXN-QXM-1104',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
        logger: log.logger,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('QXN → QXM'), findsOneWidget);
    expect(_middlewareTrail(log), [
      (OrbitalLogEventName.middlewareRunning, 'AuthGuardMiddleware'),
      (OrbitalLogEventName.middlewareSuccess, 'AuthGuardMiddleware'),
      // The branch root (/bookings) is pushed under the ticket, so the
      // Bookings middleware runs for both and continues both times.
      (OrbitalLogEventName.middlewareRunning, 'BookingsTicketMiddleware'),
      (OrbitalLogEventName.middlewareSuccess, 'BookingsTicketMiddleware'),
      (OrbitalLogEventName.middlewareRunning, 'BookingsTicketMiddleware'),
      (OrbitalLogEventName.middlewareSuccess, 'BookingsTicketMiddleware'),
    ]);
    expect(
      log
          .named(OrbitalLogEventName.middlewareRunning)
          .every((event) => event.details['async'] == false),
      isTrue,
      reason: 'both middlewares are synchronous',
    );
  });

  testWidgets('signed out, the shell guard redirects to /auth with '
      'redirectTo and the Bookings middleware never runs; signing in '
      'returns to the deep-linked ticket inside the Bookings tab (R17)', (
    tester,
  ) async {
    final log = OrbitalEventLog();
    final session = AuthSessionController();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/bookings/OB-QXN-QXM-1104',
        session: session,
        restClient: FlakyRestClient(),
        logger: log.logger,
      ),
    );
    await tester.pumpAndSettle();

    final redirect = log.named(OrbitalLogEventName.middlewareRedirecting);
    expect(redirect, hasLength(1));
    expect(redirect.single.details['middleware'], 'AuthGuardMiddleware');
    final target = Uri.parse(
      testDelegate(tester).currentConfiguration!.toString(),
    );
    expect(target.path, '/auth');
    // The guard runs on the shell route, so it sees the shell's own URI.
    // Orbital 0.6.0 holds the tab deep link as a pending shell navigation
    // and applies it once the shell mounts after sign-in.
    expect(target.queryParameters['redirectTo'], '/app');
    expect(
      _middlewareTrail(log).map((entry) => entry.$2),
      isNot(contains('BookingsTicketMiddleware')),
    );

    await logIn(tester);

    expect(session.isLoggedIn, isTrue);
    expect(find.text('QXN → QXM'), findsOneWidget);
    // The deep-linked ticket is alone in its stack: Back opens the list.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Your bookings'), findsOneWidget);
  });
}
