import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';

import 'helpers/app_start.dart';
import 'helpers/linked_trip.dart';
import 'helpers/log_in.dart';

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

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(
        find.text('Pick up your trips where you left them.'),
        findsOneWidget,
      );

      await logIn(tester);
      await expectOpenedTripLinkedInBookings(tester);
    } finally {
      sessionTimeoutController.dispose();
    }
  });
}
