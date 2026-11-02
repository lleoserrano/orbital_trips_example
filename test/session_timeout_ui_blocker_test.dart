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
  });

  testWidgets('session timeout sign-out releases UI blocker after teardown', (
    tester,
  ) async {
    final blockedSnapshots = <bool>[];
    void recordBlocked() {
      blockedSnapshots.add(uiBlocker.blocked);
    }

    uiBlocker.addListener(recordBlocked);
    addTearDown(() => uiBlocker.removeListener(recordBlocked));

    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await pumpPastSplash(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await logIn(tester);
      expect(find.byType(TripsFloatingNavBar), findsOneWidget);

      await tester.pump(const Duration(minutes: 2));
      await tester.pumpAndSettle();

      expect(blockedSnapshots, contains(isTrue));
      expect(uiBlocker.blocked, isFalse);
      expect(
        find.text('Pick up your trips where you left them.'),
        findsOneWidget,
      );
    } finally {
      sessionTimeoutController.dispose();
    }
  });
}
