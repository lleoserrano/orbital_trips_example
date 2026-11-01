import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';

import 'helpers/app_start.dart';
import 'helpers/log_in.dart';
import 'helpers/shell_teardown_probe.dart';

void main() {
  /// Sends the app to the background for [duration], then brings it back.
  /// The background timeout reads wall-clock time through
  /// `sessionTimeoutController.now`, so [advanceClock] moves it in step with
  /// the fake timers.
  Future<void> background(
    WidgetTester tester,
    Duration duration, {
    required void Function(Duration) advanceClock,
  }) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    advanceClock(duration);
    await tester.pump(duration);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  // AppRouter.tripsRouter and sessionTimeoutController are app-wide
  // singletons, so both cases run in one flow: 29s keeps the session, then
  // 30s ends it.
  testWidgets('29s in the background keeps the session in the shell; 30s '
      'signs the traveler out, disposes every branch before landing on '
      'sign-in, and shows a notice', (tester) async {
    var clock = DateTime(2026, 11, 1, 9);
    sessionTimeoutController.now = () => clock;
    void advanceClock(Duration duration) => clock = clock.add(duration);
    ShellTeardownProbe? probe;
    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await pumpPastSplash(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await logIn(tester);
      expect(authSessionController.isLoggedIn, isTrue);
      probe = ShellTeardownProbe();

      // Just under the threshold: nothing happens.
      await background(
        tester,
        const Duration(seconds: 29),
        advanceClock: advanceClock,
      );
      expect(authSessionController.isLoggedIn, isTrue);
      expect(find.byType(TripsFloatingNavBar), findsOneWidget);
      expect(find.text('Your trips'), findsOneWidget);
      expect(appShellController.currentShell, isNotNull);
      expect(probe.branchScopesDisposed, isEmpty);
      expect(find.byType(SnackBar), findsNothing);

      // At the threshold: signed out on resume.
      await background(
        tester,
        const Duration(seconds: 30),
        advanceClock: advanceClock,
      );
      expect(authSessionController.isLoggedIn, isFalse);
      expect(
        AppRouter.tripsRouter.routerDelegate.currentConfiguration.toString(),
        '/auth',
      );
      expect(
        find.text('Pick up your trips where you left them.'),
        findsOneWidget,
      );
      expect(find.byType(TripsFloatingNavBar), findsNothing);
      expect(
        find.widgetWithText(
          SnackBar,
          'Signed out after a period of inactivity.',
        ),
        findsOneWidget,
      );

      // The explicit disposeBranches() ran first: every branch scope was
      // gone when /auth was pushed, and none was created again.
      expect(probe.branchScopesDisposedAtAuthNavigation, shellBranchScopes);
      expect(probe.branchScopesCreated, isEmpty);
      expect(appShellController.currentShell, isNull);
      expect(
        AppRouter.tripsRouter.routerDelegate.debugSnapshot().shellBranchCount,
        -1,
      );

      // Let the snackbar run out so no timer outlives the test.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    } finally {
      probe?.dispose();
      sessionTimeoutController
        ..dispose()
        ..now = DateTime.now;
    }
  });
}
