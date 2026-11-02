import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';

import 'helpers/app_start.dart';

void main() {
  testWidgets('unmounting the app cancels the inactivity timer, so an idle '
      'session outlives the widget tree', (tester) async {
    await tester.pumpWidget(OrbitalTripsApp(key: UniqueKey()));
    await pumpPastSplash(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    authSessionController.login();

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 3));

    expect(authSessionController.isLoggedIn, isTrue);
  });
}
