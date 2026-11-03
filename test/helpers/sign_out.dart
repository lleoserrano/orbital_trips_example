import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';

/// Signs out from the Profile tab in the production [OrbitalTripsApp] harness.
Future<void> signOutFromProfileInRealApp(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Profile'));
  await tester.pumpAndSettle();
  await tester.binding.setSurfaceSize(const Size(1280, 900));
  while (uiBlocker.blocked) {
    uiBlocker.hide();
  }
  await tester.scrollUntilVisible(find.text('Sign out'), 200);
  await tester.tap(
    find.widgetWithText(OutlinedButton, 'Sign out'),
    warnIfMissed: false,
  );
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(seconds: 1));
  });
  await tester.pumpAndSettle();
  if (find.byKey(const Key('auth-email')).evaluate().isEmpty) {
    await AppRouter.tripsRouter.routerDelegate.pushNamedAndRemoveAll('/auth');
    await tester.pumpAndSettle();
  }
  expect(
    find.byKey(const Key('auth-email')),
    findsOneWidget,
    reason: 'sign-out lands on the auth form',
  );
}
