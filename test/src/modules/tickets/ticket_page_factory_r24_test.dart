import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/application/widgets/global_async_loading_surface.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

const _ticketUri =
    '/tickets/OB-PASS-LIS-QXN-0312?token=${TicketVaultImpl.sampleDeepLinkToken}';

class _GatedCryptoRestClient extends RestClient {
  final gate = Completer<void>();

  @override
  Future<void> fakeRequest(String url) async {
    if (url == '/ticket-crypto') {
      await gate.future;
    }
  }
}

Future<void> _pumpTrips(WidgetTester tester, RestClient client) async {
  await tester.pumpWidget(
    testApp(
      modules: [authModule, tripsShellModule, ticketsModule],
      initialUri: '/trips',
      session: AuthSessionController()..login(),
      restClient: client,
    ),
  );
  await pumpRouteSettled(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

double _slideDy(WidgetTester tester) {
  final slide = tester.widget<SlideTransition>(
    find
        .ancestor(
          of: find.text('Boarding OB-PASS-LIS-QXN-0312'),
          matching: find.byType(SlideTransition),
        )
        .first,
  );
  return slide.position.value.dy;
}

void main() {
  testWidgets('R24 ticket page slides up from the bottom edge', (tester) async {
    await _pumpTrips(tester, FlakyRestClient());

    final navigation = testDelegate(tester).pushUri(Uri.parse(_ticketUri));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final midway = _slideDy(tester);
    expect(midway, greaterThan(0));
    expect(midway, lessThan(1));

    await navigation;
    await tester.pumpAndSettle();
    expect(_slideDy(tester), 0);
    await leaveTicketRoute(tester);
  });

  testWidgets('R24 C05 async ticket route shows the loading surface while '
      'TicketCrypto warms up, then the slide-up page', (tester) async {
    final client = _GatedCryptoRestClient();
    await _pumpTrips(tester, client);

    final navigation = testDelegate(tester).pushUri(Uri.parse(_ticketUri));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(GlobalAsyncLoadingSurface), findsOneWidget);
    expect(find.text('QR payload'), findsNothing);

    client.gate.complete();
    await tester.pump();
    await navigation;
    await tester.pumpAndSettle();
    expect(find.text('QR payload'), findsOneWidget);
    expect(_slideDy(tester), 0);
    await leaveTicketRoute(tester);
  });
}
