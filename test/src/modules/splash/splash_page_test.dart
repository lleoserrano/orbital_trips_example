import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/config/app_config.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/log_in.dart';
import '../../../helpers/test_router.dart';

const _fakeRequest = Duration(seconds: 2);
const _splashHold = Duration(milliseconds: 1200);

void main() {
  testWidgets('shows the loading state while AppConfig resolves, then the '
      'splash, then onboarding (C04, R22)', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [splashModule, onboardingModule, authModule],
        initialUri: '/splash',
      ),
    );
    await pumpRouteSettled(tester);

    // The async AppConfig binding is still on its 2s fake request: the
    // router shows the splash route's own loading view, not the page.
    expect(find.bySemanticsLabel('Preparing your trips'), findsOneWidget);
    expect(find.text('preview build · sample data'), findsNothing);

    await tester.pump(_fakeRequest);
    // Let the loading page's exit transition finish.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('Preparing your trips'), findsNothing);
    expect(find.text('preview build · sample data'), findsOneWidget);
    expect(find.text('Every leg of the trip, in one place.'), findsNothing);

    await tester.pump(_splashHold);
    await tester.pumpAndSettle();
    expect(find.text('Every leg of the trip, in one place.'), findsOneWidget);
    // Replaced, not pushed: onboarding has nothing to go back to.
    expect(find.text('preview build · sample data'), findsNothing);
    expect(
      testDelegate(tester).debugSnapshot().stackEntries.map((e) => e.uri),
      ['/onboarding'],
    );
  });

  testWidgets('with onboarding switched off, the splash goes to the shell, '
      'whose guard asks for sign-in and then opens Trips', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [splashModule, onboardingModule, authModule, tripsShellModule],
        initialUri: '/splash',
        restClient: FlakyRestClient(),
        appConfigRepository: FakeAppConfigRepository(
          const AppConfig(onboardingEnabled: false, channel: 'beta'),
        ),
      ),
    );
    await pumpRouteSettled(tester);
    expect(find.text('beta build · sample data'), findsOneWidget);

    await tester.pump(_splashHold);
    await tester.pumpAndSettle();
    expect(find.text('Every leg of the trip, in one place.'), findsNothing);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(
      Uri.parse(
        '${testDelegate(tester).currentConfiguration}',
      ).queryParameters['redirectTo'],
      '/app',
    );

    await logIn(tester);
    expect(find.byType(TripsFloatingNavBar), findsOneWidget);
    expect(find.text('Your trips'), findsOneWidget);
  });
}
