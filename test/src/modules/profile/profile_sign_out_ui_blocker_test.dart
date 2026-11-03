import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets('profile sign-out shows UI blocker while branches dispose', (
    tester,
  ) async {
    await pumpSignedInTripsShell(tester);
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Avery Voyager'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    await tester.tap(find.text('Sign out'));
    expect(uiBlocker.blocked, isTrue);

    await tester.pumpAndSettle();
    expect(uiBlocker.blocked, isFalse);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'profile sign-out releases UI blocker after navigation completes',
    (tester) async {
      final session = AuthSessionController()..login();
      await pumpSignedInTripsShell(tester, session: session);
      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Avery Voyager'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Sign out'), 200);
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      expect(session.isLoggedIn, isFalse);
      expect(uiBlocker.blocked, isFalse);
    },
  );
}
