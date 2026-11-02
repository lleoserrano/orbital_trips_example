import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/controller/membership_controller.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/premium_pages.dart';

import '../../../helpers/orbital_scope_harness.dart';

void main() {
  testWidgets('PremiumLoungesPage shows Guest when membership is inactive', (
    tester,
  ) async {
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<MembershipController>(
          (_) => MembershipController(),
        ),
      ],
    );
    addTearDown(scope.dispose);
    await pumpWithOrbitalScope(
      tester,
      scope: scope,
      routeContext: OrbitalRouteContext(
        uri: Uri.parse('/premium/lounges'),
        path: '/premium/lounges',
        pathParams: const {},
        queryParams: const {},
        queryParametersAll: const {},
        fragment: '',
        arguments: null,
        scope: scope,
      ),
      child: const PremiumLoungesPage(),
    );
    expect(find.text('Plan: Guest'), findsOneWidget);
  });
}
