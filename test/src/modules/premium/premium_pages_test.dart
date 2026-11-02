import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_module.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/controller/membership_controller.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/premium_pages.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/orbital_scope_harness.dart';
import '../../../helpers/test_router.dart';

void main() {
  testWidgets('non-member Profile lounges entry lands on upsell', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, premiumModule],
        initialUri: '/profile',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Orbital+ lounges'));
    await tester.pumpAndSettle();
    expect(find.text('Join Orbital+ (sample)'), findsOneWidget);
  });

  testWidgets('upsell join enrolls Orbital+ and opens lounges', (tester) async {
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
    await tester.tap(find.text('Join Orbital+ (sample)'));
    await tester.pumpAndSettle();
    expect(membership.isPremium, isTrue);
    expect(find.text('Plan: Orbital+'), findsOneWidget);
  });

  testWidgets('a member opens the QXM Ridge lounge from the list', (
    tester,
  ) async {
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
    await tester.tap(find.text('Join Orbital+ (sample)'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('QXM Ridge lounge'));
    await tester.pumpAndSettle();

    expect(find.text('Lounge qxm-ridge'), findsOneWidget);
  });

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
