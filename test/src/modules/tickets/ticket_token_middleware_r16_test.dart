import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

const _sampleTicketId = 'OB-PASS-QXX-QXN-0312';

Future<void> _pumpTrips(WidgetTester tester) async {
  await tester.pumpWidget(
    testApp(
      modules: [authModule, tripsShellModule, ticketsModule],
      initialUri: '/trips',
      session: AuthSessionController()..login(),
      restClient: FlakyRestClient(),
    ),
  );
  await pumpRouteSettled(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  expect(find.text('Your trips'), findsOneWidget);
}

void main() {
  testWidgets('R16 invalid token blocks navigation, sets lastBlocked and '
      'keeps the previous page', (tester) async {
    await _pumpTrips(tester);

    final delegate = testDelegate(tester);
    final before = delegate.debugSnapshot().currentUri;
    expect(delegate.engine.lastBlocked, isNull);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(
        Uri.parse('/tickets/$_sampleTicketId?token=wrong-token'),
      ),
    );

    expect(find.text('Your trips'), findsOneWidget);
    expect(find.text('Boarding $_sampleTicketId'), findsNothing);
    // P-5: `uri` stays raw for programmatic use; `redactedUri` is the form
    // the app shows and logs (no app-side rewrite of lastBlocked).
    expect(
      delegate.engine.lastBlocked,
      isA<OrbitalNavigationBlockedException>()
          .having(
            (blocked) => blocked.redactedUri,
            'redactedUri',
            '/tickets/$_sampleTicketId?<redacted>',
          )
          .having(
            (blocked) => blocked.uri.path,
            'uri.path',
            '/tickets/$_sampleTicketId',
          ),
    );
    expect(delegate.debugSnapshot().currentUri, before);
  });

  testWidgets('R16 missing token query blocks navigation', (tester) async {
    await _pumpTrips(tester);
    final delegate = testDelegate(tester);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(Uri.parse('/tickets/$_sampleTicketId')),
    );

    expect(find.text('Boarding $_sampleTicketId'), findsNothing);
    expect(delegate.engine.lastBlocked, isNotNull);
  });

  testWidgets('R16 empty token query blocks navigation', (tester) async {
    await _pumpTrips(tester);
    final delegate = testDelegate(tester);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(Uri.parse('/tickets/$_sampleTicketId?token=')),
    );

    expect(find.text('Boarding $_sampleTicketId'), findsNothing);
    expect(delegate.engine.lastBlocked, isNotNull);
  });

  testWidgets('R16 another ticket orbit-board token blocks navigation', (
    tester,
  ) async {
    await _pumpTrips(tester);
    final delegate = testDelegate(tester);
    final otherToken = TicketVaultImpl.tokenForBookingId('OB-QXN-QXM-1104');

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(
        Uri.parse('/tickets/$_sampleTicketId?token=$otherToken'),
      ),
    );

    expect(find.text('Boarding $_sampleTicketId'), findsNothing);
    expect(delegate.engine.lastBlocked, isNotNull);
  });
}
