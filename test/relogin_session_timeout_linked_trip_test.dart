import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';

import 'helpers/app_start.dart';
import 'helpers/linked_trip.dart';
import 'helpers/log_in.dart';

void main() {
  // AppRouter.tripsRouter and sessionTimeoutController are app-wide
  // singletons, so both sessions run in one test against the real app and
  // the real shell.
  testWidgets('after an inactivity sign-out and signing in again, opening '
      'a trip still links it in Bookings (S04/R47)', (tester) async {
    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await pumpPastSplash(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();

      await logIn(tester);
      await expectOpenedTripLinkedInBookings(tester);

      // Two idle minutes end the session.
      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();
      expect(authSessionController.isLoggedIn, isFalse);
      expect(
        find.widgetWithText(
          SnackBar,
          'Signed out after a period of inactivity.',
        ),
        findsOneWidget,
      );

      await logIn(tester);
      await expectOpenedTripLinkedInBookings(tester);
    } finally {
      sessionTimeoutController.dispose();
    }
  });
}
