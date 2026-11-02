import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_explore.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import 'helpers/test_router.dart';

void main() {
  testWidgets('disposing module:/explore while WeatherService is pending '
      'leaves no uncaught error', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/explore',
        session: AuthSessionController()..login(),
        // Real latency: the weather request stays pending for 2s.
        restClient: RestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    expect(find.byType(SkeletonExplore), findsOneWidget);

    final router =
        tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
            as OrbitalRouter;
    await tester.pumpWidget(const SizedBox());
    router.dispose();

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
