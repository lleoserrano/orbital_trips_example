import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_guard_middleware.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_module.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/controller/membership_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  test('R18 PremiumGuard appliesTo excludes upsell path', () {
    const guard = PremiumGuard();
    final scope = OrbitalContainer.createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );
    scope.register(
      OrbitalBinding.singleton<MembershipController>(
        (_) => MembershipController(),
      ),
    );
    scope.initialize();

    final upsellContext = OrbitalRouteContext(
      uri: Uri.parse('/premium/upsell'),
      path: '/premium/upsell',
      pathParams: const {},
      queryParams: const {},
      queryParametersAll: const {},
      fragment: '',
      arguments: null,
      scope: scope,
    );
    expect(guard.appliesTo(upsellContext), isFalse);

    final loungesContext = OrbitalRouteContext(
      uri: Uri.parse('/premium/lounges'),
      path: '/premium/lounges',
      pathParams: const {},
      queryParams: const {},
      queryParametersAll: const {},
      fragment: '',
      arguments: null,
      scope: scope,
    );
    expect(guard.appliesTo(loungesContext), isTrue);
  });

  testWidgets(
    'R36 reactivation re-runs PremiumGuard after membership expires',
    (tester) async {
      final membership = MembershipController();
      await tester.pumpWidget(
        testApp(
          modules: [authModule, tripsShellModule, premiumModule],
          initialUri: '/premium/upsell',
          session: AuthSessionController()..login(),
          membership: membership,
          restClient: FlakyRestClient(),
        ),
      );
      await tester.pumpAndSettle();
      membership.enrollOrbitalPlus();
      await testDelegate(
        tester,
      ).pushUri(Uri.parse('/premium/lounges/qxn-harbor'));
      await tester.pumpAndSettle();
      expect(find.text('Lounge qxn-harbor'), findsOneWidget);

      membership.expireMembership();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      expect(find.text('Join Orbital+ (sample)'), findsOneWidget);
      expect(find.text('Lounge qxn-harbor'), findsNothing);
    },
  );
}
