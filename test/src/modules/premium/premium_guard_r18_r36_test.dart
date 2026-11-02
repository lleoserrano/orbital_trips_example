import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/lab/lab_module.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_guard_middleware.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_module.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/controller/membership_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

Future<MembershipController> _pumpProfile(WidgetTester tester) async {
  final membership = MembershipController();
  await tester.pumpWidget(
    testApp(
      modules: [authModule, tripsShellModule, premiumModule, labModule],
      initialUri: '/profile',
      session: AuthSessionController()..login(),
      membership: membership,
      restClient: FlakyRestClient(),
    ),
  );
  await pumpRouteSettled(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  return membership;
}

Future<void> _openHarborLounge(WidgetTester tester) async {
  await navigateAndSettle(
    tester,
    () => testDelegate(tester).pushUri(Uri.parse('/premium/lounges')),
  );
  await tester.tap(find.text('QXN Harbor lounge'));
  await tester.pumpAndSettle();
  expect(find.text('Lounge qxn-harbor'), findsOneWidget);
}

void main() {
  test('R18 PremiumGuard appliesTo excludes only the upsell path', () {
    const guard = PremiumGuard();
    final scope = OrbitalContainer.createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );
    OrbitalRouteContext at(String path) => OrbitalRouteContext(
      uri: Uri.parse(path),
      path: path,
      pathParams: const {},
      queryParams: const {},
      queryParametersAll: const {},
      fragment: '',
      arguments: null,
      scope: scope,
    );

    expect(guard.appliesTo(at('/premium/upsell')), isFalse);
    expect(guard.appliesTo(at('/premium/lounges')), isTrue);
    expect(guard.appliesTo(at('/premium/lounges/qxn-harbor')), isTrue);
  });

  testWidgets('R18 a non-member is redirected to upsell, and upsell itself '
      'opens without a redirect loop', (tester) async {
    await _pumpProfile(tester);
    final delegate = testDelegate(tester);

    await navigateAndSettle(
      tester,
      () => delegate.pushUri(Uri.parse('/premium/lounges')),
    );
    expect(find.text('Join Orbital+ (sample)'), findsOneWidget);
    expect(delegate.debugSnapshot().currentUri, '/premium/upsell');
    expect(delegate.engine.lastError, isNull);
  });

  testWidgets('R18 a member opens lounges without a redirect', (tester) async {
    final membership = await _pumpProfile(tester);
    membership.enrollOrbitalPlus();

    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushUri(Uri.parse('/premium/lounges')),
    );

    expect(find.text('Plan: Orbital+'), findsOneWidget);
    expect(find.text('Join Orbital+ (sample)'), findsNothing);
  });

  testWidgets('R36 membership expiring on a sub-page redirects to upsell on '
      'pop-back', (tester) async {
    final membership = await _pumpProfile(tester);
    membership.enrollOrbitalPlus();
    await _openHarborLounge(tester);

    expect(find.text('Let membership expire (sample)'), findsNothing);
    membership.expireMembership();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Join Orbital+ (sample)'), findsOneWidget);
    expect(find.text('QXN Harbor lounge'), findsNothing);
    expect(testDelegate(tester).debugSnapshot().currentUri, '/premium/upsell');
  });

  testWidgets('R36 the Lab demo button expires the membership, and going back '
      'to the lounge redirects to upsell', (tester) async {
    final membership = await _pumpProfile(tester);
    membership.enrollOrbitalPlus();
    await _openHarborLounge(tester);
    await navigateAndSettle(
      tester,
      () => testDelegate(tester).pushUri(Uri.parse('/lab')),
    );

    await tester.tap(find.text('Let membership expire (sample)'));
    expect(membership.isPremium, isFalse);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Join Orbital+ (sample)'), findsOneWidget);
    expect(testDelegate(tester).debugSnapshot().currentUri, '/premium/upsell');
  });

  testWidgets('R36 an active membership returns to lounges on pop-back', (
    tester,
  ) async {
    final membership = await _pumpProfile(tester);
    membership.enrollOrbitalPlus();
    await _openHarborLounge(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('QXN Harbor lounge'), findsOneWidget);
    expect(find.text('Join Orbital+ (sample)'), findsNothing);
  });
}
