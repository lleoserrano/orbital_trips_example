import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/theme/app_theme.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

/// A 375x667 phone with the system text size doubled: any RenderFlex
/// overflow fails the test, so these screens must stay readable at large
/// Dynamic Type / font scale settings.
void _smallPhoneLargeText(WidgetTester tester) {
  tester.view.physicalSize = const Size(375, 667);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  for (final (name, uri, expected) in [
    ('onboarding', '/onboarding', 'Get started'),
    ('sign-in', '/auth', 'Pick up your trips where you left them.'),
    ('not-found', '/nowhere', 'Lost in transit'),
  ]) {
    testWidgets('$name fits a small phone at 2x text', (tester) async {
      _smallPhoneLargeText(tester);
      await tester.pumpWidget(
        testApp(modules: [onboardingModule, authModule], initialUri: uri),
      );
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
    });
  }

  testWidgets('the shell and its floating nav bar fit at 2x text, in dark '
      'mode too', (tester) async {
    _smallPhoneLargeText(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      testApp(
        modules: [tripsShellModule],
        initialUri: '/trips',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your trips'), findsOneWidget);
    expect(find.byType(TripsFloatingNavBar), findsOneWidget);
    for (final label in ['Trips', 'Explore', 'Bookings', 'Profile']) {
      expect(find.byTooltip(label), findsOneWidget);
    }
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
  });
}
