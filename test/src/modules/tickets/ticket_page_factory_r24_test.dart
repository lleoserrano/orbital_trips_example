import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R24 ticket async route uses slide-up transition', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, ticketsModule],
        initialUri:
            '/tickets/TK-LIS-TYO-0312?token=${TicketVaultImpl.sampleDeepLinkToken}',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final boarding = find.text('Boarding TK-LIS-TYO-0312');
    expect(boarding, findsOneWidget);
    final route = ModalRoute.of(tester.element(boarding));
    expect(route, isA<PageRouteBuilder<void>>());
    await leaveTicketRoute(tester);
  });
}
