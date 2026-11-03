import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/lab/lab_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('the lab is guarded: signed out goes to sign-in', (tester) async {
    await tester.pumpWidget(
      testApp(modules: [authModule, labModule], initialUri: '/lab'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(find.text('Lab'), findsNothing);
  });

  testWidgets('signed in, the lab shows a placeholder', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, labModule],
        initialUri: '/lab',
        session: AuthSessionController()..login(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lab'), findsOneWidget);
    expect(
      find.textContaining('Experiments arrive in later phases'),
      findsOneWidget,
    );
  });

  testWidgets('R30 lab Fail startup navigates to splash with fail flag', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [splashModule, onboardingModule, authModule, labModule],
        initialUri: '/lab',
        session: AuthSessionController()..login(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fail startup'));
    await pumpRouteSettled(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('Startup configuration failed'), findsOneWidget);
  });
}
