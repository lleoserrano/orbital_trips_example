import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';

import 'helpers/log_in.dart';

void main() {
  testWidgets('X03 ORB-6 F3 cold-start deep link while signed out goes '
      'through /auth and lands back on that tab', (tester) async {
    // Must be set before AppRouter.router is first read: its initialUri
    // comes from the platform's default route.
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/bookings';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await tester.pumpAndSettle();

      // A deep link skips the splash; the shell's auth guard redirected it
      // to sign-in.
      expect(find.bySemanticsLabel('Preparing your trips'), findsNothing);
      expect(
        find.text('Pick up your trips where you left them.'),
        findsOneWidget,
      );
      expect(find.byType(TripsFloatingNavBar), findsNothing);

      await logIn(tester);

      // Back on the original destination, not the default Trips tab.
      expect(find.text('Your bookings'), findsOneWidget);
      expect(find.text('Your trips'), findsNothing);
      expect(
        tester
            .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
            .activeIndex,
        2,
      );
    } finally {
      // The app attaches the 2-minute idle timer; cancel it so no timer is
      // left pending when the test ends.
      sessionTimeoutController.dispose();
    }
  });
}
