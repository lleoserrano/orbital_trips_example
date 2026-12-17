import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets(
    'X08 ORB-28 Book this trip escalates with TripSummary on the root stack',
    (tester) async {
      await tester.pumpWidget(
        testApp(
          modules: [authModule, tripsShellModule, bookingModule],
          initialUri: '/trips/qxx-qxm-2027',
          session: AuthSessionController()..login(),
          restClient: FlakyRestClient(),
        ),
      );
      await pumpRouteSettled(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Book this trip'));
      await tester.pumpAndSettle();

      expect(find.text('Book flight'), findsOneWidget);
      expect(find.text('Waiting for trip summary…'), findsNothing);
      expect(find.text('Vexley → Spires'), findsOneWidget);
      expect(find.textContaining('Orbitair QXN → QXM'), findsOneWidget);
      expect(
        testDelegate(tester).currentConfiguration,
        Uri.parse('/booking/flight'),
      );
    },
  );
}
