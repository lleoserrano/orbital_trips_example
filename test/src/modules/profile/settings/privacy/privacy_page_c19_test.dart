import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../../../helpers/test_router.dart';

void main() {
  testWidgets('C19 privacy page applies verbose preset chip', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/profile/settings/privacy',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'verbose'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Log level preset'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'verbose'), findsOneWidget);
  });
}
