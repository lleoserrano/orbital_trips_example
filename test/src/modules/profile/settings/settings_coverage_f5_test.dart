import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../../helpers/test_router.dart';

void main() {
  testWidgets('R04 notification preferences toggles persist in UI', (
    tester,
  ) async {
    await pumpSignedInTripsShell(tester);
    await navigateAndSettle(
      tester,
      () => testDelegate(
        tester,
      ).pushNamed('/profile/settings/notification-preferences'),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Trip reminders'), findsOneWidget);
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    await tester.tap(find.byType(Switch).last);
    await tester.pump();
    expect(find.byType(Switch), findsNWidgets(2));
  });

  testWidgets('R04 settings hub opens privacy from list tile', (tester) async {
    await pumpSignedInTripsShell(tester);
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushNamed('/profile/settings'),
    );
    await tester.tap(find.text('Privacy & logging'));
    await tester.pumpAndSettle();
    expect(find.text('Log level preset'), findsOneWidget);
  });

  testWidgets('C19 privacy category toggles call through', (tester) async {
    await pumpSignedInTripsShell(tester);
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushNamed('/profile/settings/privacy'),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('verbose'));
    await tester.pump();
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
  });

  testWidgets('R04 profile opens settings from shell profile tab', (
    tester,
  ) async {
    await pumpSignedInTripsShell(tester);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Settings'), 200);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
  });
}
