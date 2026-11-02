import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';

import 'helpers/app_start.dart';
import 'helpers/log_in.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
    sessionTimeoutController.attach();
  });

  testWidgets('session timeout sign-out releases UI blocker after teardown', (
    tester,
  ) async {
    await tester.pumpWidget(const OrbitalTripsApp());
    await pumpPastSplash(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await logIn(tester);
    expect(find.byType(TripsFloatingNavBar), findsOneWidget);

    sessionTimeoutController.onSessionTimeout();
    expect(uiBlocker.blocked, isTrue);

    await tester.pumpAndSettle();

    expect(uiBlocker.blocked, isFalse);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );

    sessionTimeoutController.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
