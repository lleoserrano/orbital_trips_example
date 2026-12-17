import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/lab/lab_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

OrbitalRouterDelegate _delegate(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  return (app.routerConfig! as OrbitalRouter).routerDelegate;
}

void main() {
  testWidgets(
    'X04 ORB-23 not-found overlays the stack: shell stays offstage and tab '
    'state survives',
    (tester) async {
      await tester.pumpWidget(
        testApp(
          modules: [authModule, tripsShellModule, labModule],
          initialUri: '/trips',
          session: AuthSessionController()..login(),
          restClient: FlakyRestClient(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Your trips'), findsOneWidget);
      expect(
        tester
            .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
            .activeIndex,
        0,
      );

      await tester.tap(find.byTooltip('Profile'));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Avery Voyager'), findsOneWidget);
      expect(
        tester
            .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
            .activeIndex,
        3,
      );

      await tester.tap(find.text('Open Lab'));
      await tester.pumpAndSettle();
      expect(find.text('Lab'), findsOneWidget);

      await _delegate(tester).pushNamed('/does-not-exist');
      await tester.pumpAndSettle();

      expect(find.text('Lost in transit'), findsOneWidget);
      expect(
        find.byType(TripsFloatingNavBar, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TripsFloatingNavBar>(
              find.byType(TripsFloatingNavBar, skipOffstage: false),
            )
            .activeIndex,
        3,
      );

      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();

      expect(find.text('Lost in transit'), findsNothing);
      expect(find.text('Lab'), findsOneWidget);
      expect(
        tester
            .widget<TripsFloatingNavBar>(
              find.byType(TripsFloatingNavBar, skipOffstage: false),
            )
            .activeIndex,
        3,
      );

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Lost in transit'), findsNothing);
      expect(find.byType(TripsFloatingNavBar), findsOneWidget);
      expect(find.text('Avery Voyager'), findsOneWidget);
      expect(find.text('Your trips'), findsNothing);
      expect(
        tester
            .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
            .activeIndex,
        3,
      );
    },
  );
}
