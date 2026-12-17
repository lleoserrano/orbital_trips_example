import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/ticket_token_middleware.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/production_trips_router.dart';
import '../../../helpers/test_router.dart';

const _fictitiousToken = 'OB-QX7-VEXLEY-TOKEN';
const _ticketId = 'OB-PASS-QXX-QXN-0312';

void main() {
  testWidgets('X06 ORB-25 P-5 blocked ticket link redacts token in messages', (
    tester,
  ) async {
    final log = OrbitalEventLog();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, ticketsModule],
        initialUri: '/trips',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
        logger: log.logger,
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    final delegate = testDelegate(tester);
    await navigateAndSettle(
      tester,
      () => delegate.pushUri(
        Uri.parse('/tickets/$_ticketId?token=$_fictitiousToken#seat-QX7'),
      ),
    );

    expect(find.text(TicketTokenMiddleware.invalidMessage), findsOneWidget);
    final blocked = delegate.engine.lastBlocked;
    expect(blocked, isA<OrbitalNavigationBlockedException>());
    switch (blocked) {
      case final OrbitalNavigationBlockedException navBlocked:
        expect(navBlocked.message, isNot(contains(_fictitiousToken)));
        expect(navBlocked.message, contains('?<redacted>'));
        expect(navBlocked.toString(), isNot(contains(_fictitiousToken)));
        expect(navBlocked.toString(), isNot(contains('seat-QX7')));
        expect(navBlocked.uri.queryParameters['token'], _fictitiousToken);
        // P-5: the redacted form the app shows and logs.
        expect(navBlocked.redactedUri, isNot(contains(_fictitiousToken)));
        expect(navBlocked.redactedUri, isNot(contains('seat-QX7')));
        expect(
          navBlocked.redactedUri,
          '/tickets/$_ticketId?<redacted>#<redacted>',
        );
      default:
        fail('expected OrbitalNavigationBlockedException');
    }

    final logged = log.events.map((e) => '${e.name}:${e.message}').join('\n');
    expect(logged, isNot(contains(_fictitiousToken)));
  });

  testWidgets(
    'X06 P-5 Lab router state shows the blocked ticket link as redactedUri',
    (tester) async {
      final router = await pumpProductionTripsRouter(
        tester,
        initialUri: Uri.parse('/lab/router-state'),
        includeLab: true,
      );
      expect(find.text('Last blocked: none'), findsOneWidget);

      await navigateAndSettle(
        tester,
        () => productionDelegate(router).pushUri(
          Uri.parse('/tickets/$_ticketId?token=$_fictitiousToken#seat-QX7'),
        ),
      );

      expect(find.text(TicketTokenMiddleware.invalidMessage), findsOneWidget);
      expect(find.text('Router state'), findsOneWidget);
      expect(
        find.text('Last blocked: /tickets/$_ticketId?<redacted>#<redacted>'),
        findsOneWidget,
      );
      expect(find.textContaining(_fictitiousToken), findsNothing);
      expect(find.textContaining('seat-QX7'), findsNothing);
    },
  );
}
