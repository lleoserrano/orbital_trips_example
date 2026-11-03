import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_profile.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/lab/lab_module.dart';
import 'package:orbital_trips_example/src/modules/profile/profile_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  late AuthSessionController session;

  setUp(() => session = AuthSessionController()..login());

  Future<void> pumpProfile(WidgetTester tester, {int failures = 0}) async {
    await tester.pumpWidget(
      testApp(
        modules: [profileModule, authModule, labModule],
        initialUri: '/profile',
        session: session,
        restClient: FlakyRestClient(failures: failures),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows a labelled loader while the profile loads', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [profileModule],
        initialUri: '/profile',
        session: session,
      ),
    );
    await pumpRouteSettled(tester);
    expect(find.byType(SkeletonProfile), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Avery Voyager'), findsOneWidget);
    expect(find.text('Premium perks: not enrolled'), findsOneWidget);
  });

  testWidgets('shows the fictitious traveler with lab and sign-out actions', (
    tester,
  ) async {
    await pumpProfile(tester);

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Avery Voyager'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    // Tests run in debug mode, where the lab entry is visible.
    await tester.tap(find.text('Open Lab'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Experiments arrive in later phases'),
      findsOneWidget,
    );
  });

  testWidgets('sign-out closes the session and lands on /auth', (tester) async {
    await pumpProfile(tester);

    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(session.isLoggedIn, isFalse);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
  });

  testWidgets('a failed load shows a friendly error and "Try again" '
      'recovers', (tester) async {
    await pumpProfile(tester, failures: 1);
    expect(
      find.textContaining("We couldn't load your profile"),
      findsOneWidget,
    );
    expect(find.text('Premium perks: not enrolled'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Avery Voyager'), findsOneWidget);
  });
}
