import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';

import 'helpers/app_start.dart';
import 'helpers/linked_trip.dart';
import 'helpers/log_in.dart';
import 'helpers/sign_out.dart';

void main() {
  // AppRouter.tripsRouter and the root singletons are app-wide, so both
  // sessions run in one test against the real app and the real shell.
  testWidgets('after Sign out and signing in again, opening a trip still '
      'links it in Bookings (S04/R47)', (tester) async {
    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await pumpPastSplash(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      await logIn(tester);
      await expectOpenedTripLinkedInBookings(tester);

      await signOutFromProfileInRealApp(tester);

      await logIn(tester);
      await expectOpenedTripLinkedInBookings(tester);
    } finally {
      AppRouter.disposeTripsRouter();
      sessionTimeoutController.dispose();
    }
  });
}
