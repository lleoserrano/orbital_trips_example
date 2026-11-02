import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/ticket_token_middleware.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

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
}

void main() {
  testWidgets('R19 onBeforeRun shows the verifying snackbar on a valid token '
      'and onAfterRun stays silent', (tester) async {
    await _pumpTrips(tester);

    final navigation = testDelegate(tester).pushUri(
      Uri.parse(
        '/tickets/OB-PASS-QXX-QXN-0312?token=${TicketVaultImpl.sampleDeepLinkToken}',
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final verifying = tester.widget<SnackBar>(
      find.widgetWithText(SnackBar, 'Verifying boarding pass…'),
    );
    expect(
      verifying.duration,
      const Duration(milliseconds: 400),
      reason: 'R19 verifying snackbar must stay on screen for 400 ms',
    );
    expect(find.text('Verifying boarding pass…'), findsOneWidget);
    await navigation;
    await tester.pumpAndSettle();

    expect(find.text('Boarding OB-PASS-QXX-QXN-0312'), findsOneWidget);
    expect(find.text(TicketTokenMiddleware.invalidMessage), findsNothing);
    await leaveTicketRoute(tester);
  });

  testWidgets('R19 onAfterRun replaces the verifying snackbar with the block '
      'message on an invalid token', (tester) async {
    await _pumpTrips(tester);

    await navigateAndSettle(
      tester,
      () => testDelegate(
        tester,
      ).pushUri(Uri.parse('/tickets/OB-PASS-QXX-QXN-0312?token=bad')),
    );
    // SnackBars dismiss on a timer; settle only proves the entrance finished.
    expect(
      find.widgetWithText(SnackBar, 'Invalid or expired ticket'),
      findsOneWidget,
    );
    expect(find.text('Verifying boarding pass…'), findsNothing);
  });

  testWidgets('R19 a repeated block starts its message on the next frame '
      'instead of waiting for the previous snackbar to exit', (tester) async {
    await _pumpTrips(tester);
    const link = '/tickets/OB-PASS-QXX-QXN-0312?token=bad';
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushUri(Uri.parse(link)),
    );

    final navigation = testDelegate(tester).pushUri(Uri.parse(link));
    await tester.pump();
    await navigation;

    final bar = tester.widget<SnackBar>(
      find.widgetWithText(SnackBar, TicketTokenMiddleware.invalidMessage),
    );
    expect(bar.animation!.status, AnimationStatus.forward);
    await tester.pumpAndSettle();
  });
}
