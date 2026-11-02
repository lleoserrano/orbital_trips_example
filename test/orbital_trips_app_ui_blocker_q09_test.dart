import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_overlay.dart';

import 'helpers/app_start.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets(
    'Q09 production OrbitalTripsApp mounts UiBlockerOverlay and absorbs taps '
    'while blocked',
    (tester) async {
      try {
        await tester.pumpWidget(const OrbitalTripsApp());
        await pumpPastSplash(tester);
        expect(find.byType(UiBlockerOverlay), findsOneWidget);

        uiBlocker.show();
        await tester.pump();

        final barrier = tester.widget<AbsorbPointer>(
          find.descendant(
            of: find.byType(UiBlockerOverlay),
            matching: find.byType(AbsorbPointer),
          ),
        );
        expect(barrier.absorbing, isTrue);

        await tester.tap(find.text('Get started'), warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('Get started'), findsOneWidget);
        expect(
          find.text('Pick up your trips where you left them.'),
          findsNothing,
        );

        uiBlocker.hide();
        await tester.pump();
      } finally {
        sessionTimeoutController.dispose();
      }
    },
  );
}
