import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';

import 'helpers/app_start.dart';
import 'helpers/log_in.dart';

void main() {
  // AppRouter.tripsRouter and sessionTimeoutController are app-wide
  // singletons, so the flow runs in one test against the real app: real
  // appBindings, the real explore module bindings and the real RestClient
  // (its 2s latency runs on the test's fake clock).
  testWidgets('signed in, the Explore tab resolves the async WeatherService '
      'and replaces the warm-up line with the weather summary (C12)', (
    tester,
  ) async {
    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await pumpPastSplash(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await logIn(tester);

      await tester.tap(find.byTooltip('Explore'));
      await tester.pumpAndSettle();
      // The shell keeps the host URL on /app; the Explore branch is index 1.
      expect(appShellController.currentShell!.activeIndex, 1);
      expect(find.text('Find your next stop'), findsOneWidget);

      // One fake weather request (2s) is the most it may take.
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(
        find.text('Sample weather for dest-qxn — mild and breezy.'),
        findsOneWidget,
      );
      expect(find.text('Weather warms up…'), findsNothing);
    } finally {
      sessionTimeoutController.dispose();
    }
  });
}
