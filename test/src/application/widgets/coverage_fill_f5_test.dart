import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/profile/profile_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R04 settings hub opens notification preferences tile', (
    tester,
  ) async {
    await pumpSignedInTripsShell(tester);
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushNamed('/profile/settings'),
    );
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('Trip reminders'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();
  });

  testWidgets('C19 privacy toggles every category switch', (tester) async {
    await pumpSignedInTripsShell(tester);
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushNamed('/profile/settings/privacy'),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    for (final preset in ['minimal', 'normal', 'verbose']) {
      await tester.tap(find.text(preset));
      await tester.pump();
    }
    final switches = find.byType(Switch);
    for (var i = 0; i < switches.evaluate().length; i++) {
      await tester.tap(switches.at(i));
      await tester.pump();
    }
  });

  testWidgets('notification preferences shows error when load fails', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, profileModule],
        initialUri: '/profile/settings/notification-preferences',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(failures: 1),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('offline'), findsOneWidget);
  });
}
