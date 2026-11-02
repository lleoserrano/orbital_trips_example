import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/main.dart' as app;
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';
import 'package:orbital_trips_example/src/application/widgets/friendly_error_view.dart';

import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';

import 'helpers/app_start.dart';
import 'helpers/log_in.dart';

void main() {
  // AppRouter.router is a `static final` field, built once per test process
  // and shared across every testWidgets block in this file. Reusing it
  // across a second `pumpWidget` leaves it mid-navigation, so the whole
  // journey is walked in a single continuous test.
  testWidgets('completes the splash -> onboarding -> auth gate -> sign-in -> '
      'tabs -> lab -> sign-out journey', (tester) async {
    final previousErrorBuilder = ErrorWidget.builder;
    try {
      app.main();
      expect(
        ErrorWidget.builder(FlutterErrorDetails(exception: Exception('boom'))),
        isA<FriendlyErrorView>(),
      );
      // Cold start lands on the splash (no platform deep link), which loads
      // AppConfig and moves on to onboarding.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Preparing your trips'), findsOneWidget);
      await pumpPastSplash(tester);

      expect(find.text('Every leg of the trip, in one place.'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Sample route from LIS to QXM'),
        findsOneWidget,
      );

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      expect(
        find.text('Pick up your trips where you left them.'),
        findsOneWidget,
      );

      await logIn(tester);

      // The shell mounts on its initial branch, Trips, with every tab
      // already loaded (eager branches).
      expect(find.text('Your trips'), findsOneWidget);
      expect(find.byType(TripsFloatingNavBar), findsOneWidget);
      for (final label in ['Trips', 'Explore', 'Bookings', 'Profile']) {
        expect(find.byTooltip(label), findsOneWidget);
      }

      await tester.tap(find.byTooltip('Explore'));
      await tester.pumpAndSettle();
      expect(find.text('Find your next stop'), findsOneWidget);

      await tester.tap(find.byTooltip('Bookings'));
      await tester.pumpAndSettle();
      expect(find.text('Your bookings'), findsOneWidget);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Avery Voyager'), findsOneWidget);
      expect(find.text('Tabs created: 4 of 4'), findsOneWidget);

      // Debug builds expose the lab from the profile tab.
      await tester.tap(find.text('Open Lab'));
      await tester.pumpAndSettle();
      expect(find.text('Lab'), findsOneWidget);
      expect(
        find.textContaining('Experiments arrive in later phases'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Avery Voyager'), findsOneWidget);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Avery Voyager'), findsOneWidget);

      // Sign out tears the shell down and returns to the sign-in page.
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(
        find.text('Pick up your trips where you left them.'),
        findsOneWidget,
      );
      expect(find.byType(TripsFloatingNavBar), findsNothing);
    } finally {
      ErrorWidget.builder = previousErrorBuilder;
      // The app attaches the 2-minute idle timer; cancel it so no timer is
      // left pending when the test ends.
      sessionTimeoutController.dispose();
    }
  });
}
