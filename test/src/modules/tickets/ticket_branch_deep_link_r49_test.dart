import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/bookings/bookings_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R49 ticket page deep link opens bookings branch at booking id', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, ticketsModule, bookingsModule],
        initialUri:
            '/tickets/TK-LIS-TYO-0312?token=${TicketVaultImpl.sampleDeepLinkToken}',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Boarding TK-LIS-TYO-0312'), findsOneWidget);

    await tester.tap(find.text('Open booking OB-LIS-QXN-0312'));
    await tester.pumpAndSettle();
    expect(find.text('Booking issued'), findsOneWidget);
    expect(find.textContaining('OB-LIS-QXN-0312'), findsWidgets);
    await leaveTicketRoute(tester);
  });
}
