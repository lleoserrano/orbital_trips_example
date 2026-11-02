import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

const _ticketUri =
    '/tickets/OB-PASS-QXX-QXN-0312?token=${TicketVaultImpl.sampleDeepLinkToken}';

void main() {
  Future<AppShellController> pumpTicket(WidgetTester tester) async {
    final shell = AppShellController();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, ticketsModule],
        initialUri: '/trips',
        session: AuthSessionController()..login(),
        shellController: shell,
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushUri(Uri.parse(_ticketUri)),
    );
    expect(find.text('Boarding OB-PASS-QXX-QXN-0312'), findsOneWidget);
    return shell;
  }

  testWidgets('R49 ticket page button opens the bookings branch at the '
      'booking', (tester) async {
    final shell = await pumpTicket(tester);

    await tester.tap(find.text('Open booking OB-QXX-QXN-0312'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Booking issued'), findsOneWidget);
    expect(find.textContaining('OB-QXX-QXN-0312'), findsWidgets);
    expect(shell.currentShell!.activeIndex, 2);
    await leaveTicketRoute(tester);
  });

  testWidgets('R49 orbitaltrips:/// booking link from the ticket page opens '
      'the bookings branch at the booking', (tester) async {
    final shell = await pumpTicket(tester);

    await tester.binding.handlePushRoute(
      'orbitaltrips:///bookings/OB-QXX-QXN-0312',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Booking issued'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(shell.currentShell!.activeIndex, 2);
    await leaveTicketRoute(tester);
  });
}
