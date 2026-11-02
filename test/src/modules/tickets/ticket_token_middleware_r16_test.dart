import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R16 invalid token blocks navigation, sets lastBlocked and '
      'keeps the previous page', (tester) async {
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

    final delegate = testDelegate(tester);
    final before = delegate.debugSnapshot().currentUri;
    expect(delegate.engine.lastBlocked, isNull);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(
        Uri.parse('/tickets/OB-PASS-LIS-QXN-0312?token=wrong-token'),
      ),
    );

    expect(find.text('Your trips'), findsOneWidget);
    expect(find.text('Boarding OB-PASS-LIS-QXN-0312'), findsNothing);
    expect(
      delegate.engine.lastBlocked,
      isA<OrbitalNavigationBlockedException>().having(
        (blocked) => blocked.uri.toString(),
        'uri',
        '/tickets/OB-PASS-LIS-QXN-0312',
      ),
    );
    expect(delegate.debugSnapshot().currentUri, before);
  });
}
