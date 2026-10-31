import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('"Get started" opens sign-in, and Back returns to onboarding', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [onboardingModule, authModule],
        initialUri: '/onboarding',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Every leg of the trip, in one place.'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Sample route from LIS to TYO'),
      findsOneWidget,
    );

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Every leg of the trip, in one place.'), findsOneWidget);
  });
}
