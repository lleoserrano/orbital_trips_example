import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

class _RecordingRestClient extends RestClient {
  final cryptoRequests = <String>[];

  @override
  Future<void> fakeRequest(String url) async {
    if (url == '/ticket-crypto') {
      cryptoRequests.add(url);
    }
  }
}

void main() {
  testWidgets('C05 TicketCrypto lazySingletonAsync stays unbuilt on a blocked '
      'link and signs the QR once the ticket page opens', (tester) async {
    final client = _RecordingRestClient();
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
    final delegate = testDelegate(tester);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(
        Uri.parse('/tickets/OB-PASS-QXX-QXN-0312?token=bad'),
      ),
    );
    expect(client.cryptoRequests, isEmpty);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(
        Uri.parse(
          '/tickets/OB-PASS-QXX-QXN-0312?token=${TicketVaultImpl.sampleDeepLinkToken}',
        ),
      ),
    );
    expect(client.cryptoRequests, hasLength(1));
    expect(find.text('orbit-signing-v1:OB-PASS-QXX-QXN-0312'), findsOneWidget);
    await leaveTicketRoute(tester);
  });
}
