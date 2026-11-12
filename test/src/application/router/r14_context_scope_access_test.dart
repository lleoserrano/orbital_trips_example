import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/shell/shell_peer_controllers.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trips_list_controller.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets(
    'R14 context orbitalScope, maybeOrbitalScope, route context and getOrbital',
    (tester) async {
      await pumpSignedInTripsShell(tester);
      final tripsContext = tester.element(find.text('Your trips'));

      expect(tripsContext.orbitalScope, isNotNull);
      expect(tripsContext.maybeOrbitalScope, same(tripsContext.orbitalScope));
      expect(tripsContext.orbitalRouteContext.uri.path, '/trips');
      expect(
        tripsContext.maybeOrbitalRouteContext,
        same(tripsContext.orbitalRouteContext),
      );
      expect(
        tripsContext.getOrbital<AuthSessionController>().isLoggedIn,
        isTrue,
      );
      expect(
        tripsContext.getOrbital<TripsListController>(),
        same(tripsContext.orbitalScope.get<TripsListController>()),
      );
      expect(
        tripsContext.getOrbital<ShellPeerControllers>().tripsList,
        same(tripsContext.getOrbital<TripsListController>()),
      );

      final appContext = tester.element(find.byType(MaterialApp));
      expect(appContext.maybeOrbitalScope, isNull);
      expect(appContext.maybeOrbitalRouteContext, isNull);
    },
  );
}
