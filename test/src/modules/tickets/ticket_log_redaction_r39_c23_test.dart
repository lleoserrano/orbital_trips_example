import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';

const _secret = TicketVaultImpl.sampleDeepLinkToken;
const _ticketUri = '/tickets/TK-LIS-TYO-0312?token=$_secret';

void main() {
  bool eventContainsSecret(OrbitalLogEvent event) =>
      event.message.contains(_secret) ||
      event.details.values.any(
        (value) => value is String && value.contains(_secret),
      );

  void expectNoSecretInLog(OrbitalEventLog log) {
    expect(log.events.where(eventContainsSecret), isEmpty);
  }

  testWidgets('C23 R39 push keeps token out of Orbital log events', (
    tester,
  ) async {
    final log = OrbitalEventLog();
    await tester.pumpWidget(
      testApp(
        modules: [
          authModule,
          tripsShellModule,
          ticketsModule,
          premiumModule,
          bookingModule,
        ],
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
    await delegate.pushUri(Uri.parse(_ticketUri));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expectNoSecretInLog(log);
    expect(
      delegate.debugSnapshot().currentUri.toString(),
      contains('token=$_secret'),
    );
    expect(
      log.events
          .where((e) => e.name == OrbitalLogEventName.scopeCreated)
          .map((e) => e.details['scopeName'] as String?),
      anyElement(
        allOf(
          contains('route:/tickets/TK-LIS-TYO-0312'),
          isNot(contains(_secret)),
        ),
      ),
    );
    await leaveTicketRoute(tester);
  });

  testWidgets(
    'C23 R39 pushReplacementUri redacts token in route_replace logs',
    (tester) async {
      final log = OrbitalEventLog();
      await tester.pumpWidget(
        testApp(
          modules: [authModule, tripsShellModule, ticketsModule],
          initialUri: _ticketUri,
          session: AuthSessionController()..login(),
          restClient: FlakyRestClient(),
          logger: log.logger,
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      final delegate = testDelegate(tester);
      await delegate.pushReplacementUri(
        Uri.parse('/tickets/TK-LIS-TYO-0312?token=orbit-board-TK-LIS-TYO-0312'),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expectNoSecretInLog(log);
      final replaces = log.named(OrbitalLogEventName.routeReplace);
      expect(replaces, isNotEmpty);
      for (final event in replaces) {
        expect(event.message, isNot(contains('orbit-board')));
        expect(event.message, contains('<redacted>'));
      }
      await leaveTicketRoute(tester);
    },
  );

  testWidgets('C23 R39 pushUriAndRemoveAll redacts token in logs', (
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

    await testDelegate(tester).pushUriAndRemoveAll(Uri.parse(_ticketUri));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expectNoSecretInLog(log);
    await leaveTicketRoute(tester);
  });
}
