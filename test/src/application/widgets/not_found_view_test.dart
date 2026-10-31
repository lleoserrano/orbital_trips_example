import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('a cold-start unknown link shows not-found, and "Go back" '
      'heads to the trips tab (here: through the sign-in guard)', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/no-such-place',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lost in transit'), findsOneWidget);
    expect(find.bySemanticsLabel('Lost in transit'), findsOneWidget);

    // Nothing underneath to pop to: fall back to the trips tab, which the
    // shell's guard sends to sign-in while signed out.
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Lost in transit'), findsNothing);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
  });
}
