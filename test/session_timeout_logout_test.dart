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
  // AppRouter.tripsRouter and sessionTimeoutController are app-wide
  // singletons, so the whole flow runs in one test.
  testWidgets('a touch restarts the idle countdown; two idle minutes sign '
      'the traveler out, dispose every branch before landing on sign-in, '
      'and show a notice', (tester) async {
    ShellTeardownProbe? probe;
    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await pumpPastSplash(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await logIn(tester);
      expect(find.byType(TripsFloatingNavBar), findsOneWidget);
      expect(authSessionController.isLoggedIn, isTrue);
      probe = ShellTeardownProbe();

      // 100s idle, then any touch: the countdown starts over.
      await tester.pump(const Duration(seconds: 100));
      await tester.tap(find.text('Your trips'));
      await tester.pump(const Duration(seconds: 100));
      expect(authSessionController.isLoggedIn, isTrue);
      expect(find.byType(TripsFloatingNavBar), findsOneWidget);

      // Two minutes after that touch, the session expires.
      await tester.pump(const Duration(seconds: 20));
      await tester.pumpAndSettle();

      expect(authSessionController.isLoggedIn, isFalse);
      expect(
        find.text('Pick up your trips where you left them.'),
        findsOneWidget,
      );
      expect(find.byType(TripsFloatingNavBar), findsNothing);

      // The explicit disposeBranches() ran first: every branch scope was
      // gone when /auth was pushed, and none was created again.
      expect(probe.branchScopesDisposedAtAuthNavigation, shellBranchScopes);
      expect(probe.branchScopesCreated, isEmpty);
      expect(appShellController.currentShell, isNull);
      expect(
        AppRouter.tripsRouter.routerDelegate.debugSnapshot().shellBranchCount,
        -1,
      );
      expect(
        find.widgetWithText(
          SnackBar,
          'Signed out after a period of inactivity.',
        ),
        findsOneWidget,
      );
    } finally {
      probe?.dispose();
      sessionTimeoutController.dispose();
    }
  });
}
