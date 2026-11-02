import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/ticket_token_middleware.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets(
    'R19 TicketTokenMiddleware onBeforeRun and onAfterRun are visible',
    (tester) async {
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

      final delegate = testDelegate(tester);
      final valid = Uri.parse(
        '/tickets/TK-LIS-TYO-0312?token=${TicketVaultImpl.sampleDeepLinkToken}',
      );
      await delegate.pushUri(valid);
      await tester.pump();
      expect(find.text('Verifying boarding pass…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await delegate.pop();
      await tester.pumpAndSettle();

      await delegate.pushUriAndRemoveAll(Uri.parse('/app/trips'));
      await tester.pumpAndSettle();

      await delegate.pushUri(Uri.parse('/tickets/TK-LIS-TYO-0312?token=bad'));
      await tester.pumpAndSettle();
      expect(find.text(TicketTokenMiddleware.invalidMessage), findsOneWidget);
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      await leaveTicketRoute(tester);
    },
  );
}
