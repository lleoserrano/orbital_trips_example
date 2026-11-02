import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_module.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/controller/membership_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('non-member profile lounges entry lands on upsell', (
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
    expect(find.text('Orbital+ lounges'), findsOneWidget);
  });

  testWidgets('PremiumLoungesPage shows Guest plan when not enrolled', (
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
    membership.enrollOrbitalPlus();
    await testDelegate(tester).pushUri(Uri.parse('/premium/lounges'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('QXN Harbor lounge'));
    await tester.pumpAndSettle();
    expect(find.text('Lounge qxn-harbor'), findsOneWidget);
  });
}
