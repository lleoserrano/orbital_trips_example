import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';

const _secret = TicketVaultImpl.sampleDeepLinkToken;
const _ticketUri = '/tickets/OB-PASS-LIS-QXN-0312?token=$_secret';
final _scopeName = RegExp(r'^route:/tickets/OB-PASS-LIS-QXN-0312#[0-9a-f]{8}$');

void main() {
  void expectNoToken(OrbitalEventLog log, [String token = _secret]) {
    expect(log.events, isNotEmpty);
    final leaks = log.events.where(
      (e) => '${e.message} ${e.details}'.contains(token),
    );
    expect(leaks, isEmpty);
  }

  void expectRedactedScope(OrbitalEventLog log) {
    final names = log
        .named(OrbitalLogEventName.scopeCreated)
        .map((e) => '${e.details['scopeName']}')
        .where((name) => name.startsWith('route:/tickets/'));
    expect(names, isNotEmpty);
    expect(names, everyElement(matches(_scopeName)));
  }

  List<OrbitalLogEvent> ticketReplaces(OrbitalEventLog log) => log
      .named(OrbitalLogEventName.routeReplace)
      .where((e) => '${e.details['to']}'.startsWith('/tickets/'))
      .toList();

  Future<OrbitalEventLog> pumpTrips(WidgetTester tester) async {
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
    return log;
  }

  testWidgets('C23 R39 push keeps the token out of every log event and in '
      'the debug snapshot', (tester) async {
    final log = await pumpTrips(tester);
    final delegate = testDelegate(tester);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(Uri.parse(_ticketUri)),
    );

    expectNoToken(log);
    expectRedactedScope(log);
    expect(
      delegate.debugSnapshot().currentUri.toString(),
      contains('token=$_secret'),
    );
    await leaveTicketRoute(tester);
  });

  testWidgets('C23 R39 orbitaltrips deep link logs a redacted deep_link event '
      'and keeps the token in the debug snapshot', (tester) async {
    final log = await pumpTrips(tester);

    await tester.binding.handlePushRoute(
      'orbitaltrips:///tickets/OB-PASS-LIS-QXN-0312?token=$_secret',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Boarding OB-PASS-LIS-QXN-0312'), findsOneWidget);
    expectNoToken(log);
    expectRedactedScope(log);
    expect(
      log.events.where(
        (e) => '${e.message} ${e.details}'.contains('<redacted>'),
      ),
      isNotEmpty,
    );
    expect(
      testDelegate(tester).debugSnapshot().currentUri.toString(),
      contains('token=$_secret'),
    );
    await leaveTicketRoute(tester);
  });

  testWidgets('C23 R39 pushReplacementUri route_replace events carry the '
      'redacted URI (analysis.md section 8 leak does not reproduce)', (
    tester,
  ) async {
    final log = await pumpTrips(tester);
    final delegate = testDelegate(tester);
    await navigateAndSettle(
      tester,
      () => delegate.pushUri(Uri.parse(_ticketUri)),
    );
    final replacement = TicketVaultImpl.tokenForBookingId('OB-LIS-QXN-0312');

    await navigateAndSettle(
      tester,
      () => delegate.pushReplacementUri(
        Uri.parse('/tickets/OB-PASS-LIS-QXN-0312?token=$replacement'),
      ),
    );

    final replaces = ticketReplaces(log);
    expect(replaces, isNotEmpty);
    for (final event in replaces) {
      expect('${event.details['to']}', endsWith('?<redacted>'));
    }
    expectNoToken(log);
    expectNoToken(log, replacement);
    expectRedactedScope(log);
    expect(
      delegate.debugSnapshot().currentUri.toString(),
      contains('token=$replacement'),
    );
    await leaveTicketRoute(tester);
  });

  testWidgets('C23 R39 pushUriAndRemoveAll route_replace events carry the '
      'redacted URI', (tester) async {
    final log = await pumpTrips(tester);
    final delegate = testDelegate(tester);

    await navigateAndSettle(
      tester,
      () => delegate.pushUriAndRemoveAll(Uri.parse(_ticketUri)),
    );

    expect(
      ticketReplaces(log).map((e) => e.details['to']),
      everyElement('/tickets/OB-PASS-LIS-QXN-0312?<redacted>'),
    );
    expect(ticketReplaces(log), isNotEmpty);
    expectNoToken(log);
    expect(
      delegate.debugSnapshot().currentUri.toString(),
      contains('token=$_secret'),
    );
    await leaveTicketRoute(tester);
  });

  testWidgets('C23 R39 a blocked link keeps the rejected token out of the log '
      'events', (tester) async {
    final log = await pumpTrips(tester);
    const rejected = 'rejected-qr-token';

    await navigateAndSettle(
      tester,
      () => testDelegate(
        tester,
      ).pushUri(Uri.parse('/tickets/OB-PASS-LIS-QXN-0312?token=$rejected')),
    );

    expect(log.named(OrbitalLogEventName.middlewareBlocked), isNotEmpty);
    expectNoToken(log, rejected);
  });

  for (final token in [_secret, 'rejected-qr-token']) {
    testWidgets('C23 R39 lastBlocked.toString() never carries the token: '
        '$token', (tester) async {
      await pumpTrips(tester);
      final delegate = testDelegate(tester);
      // The sample token is valid only for the sample ticket, so the link
      // to another ticket is blocked with the real secret in its URI.
      final link = '/tickets/OB-PASS-QXN-QXM-1104?token=$token';

      await navigateAndSettle(tester, () => delegate.pushUri(Uri.parse(link)));

      final blocked = delegate.engine.lastBlocked.toString();
      expect(blocked, contains('/tickets/OB-PASS-QXN-QXM-1104'));
      expect(blocked, isNot(contains(token)));
      expect(blocked, isNot(contains('token=')));
    });
  }
}
