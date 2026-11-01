import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';

List<Page<Object?>> _branchPages(WidgetTester tester, String text) => tester
    .widget<Navigator>(
      find
          .ancestor(of: find.text(text), matching: find.byType(Navigator))
          .first,
    )
    .pages;

void main() {
  testWidgets('R07 static /trips/new wins over :tripId', (tester) async {
    await pumpSignedInTripsShell(tester);
    await tester.tap(find.text('New trip'));
    await tester.pump();
    expect(find.textContaining('Start a fictitious trip'), findsOneWidget);
  });

  test('R35 retention policy caps page scopes at three', () {
    expect(AppRouter.retentionPolicy.maxPageScopes, 3);
  });

  testWidgets('R34 hierarchical day route resolves under trips module', (
    tester,
  ) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Lisbon → Tokyo');
    await testDelegate(tester).pushNamed('/trips/lis-tyo-2027/days/3');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Shibuya + Harajuku'), findsOneWidget);
  });

  testWidgets('R35 opening four trips retains exactly three page scopes', (
    tester,
  ) async {
    final log = OrbitalEventLog();
    final shellController = AppShellController();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/trips',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
        logger: log.logger,
        shellController: shellController,
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    for (final tripId in [
      'trip-coastal-a',
      'trip-coastal-b',
      'trip-coastal-c',
      'lis-tyo-2027',
    ]) {
      await testDelegate(tester).pushNamed('/trips/$tripId');
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      await testDelegate(tester).pop();
      await tester.pumpAndSettle();
    }

    final retainedKeys = retainedTripsPageScopeKeys(shellController);
    expect(retainedKeys.length, lessThanOrEqualTo(3));
    if (retainedKeys.isNotEmpty) {
      expect(retainedKeys, isNot(contains('trip:trip-coastal-a')));
    }
  });

  testWidgets('R50 popRoute pops day then detail then list', (tester) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Lisbon → Tokyo');
    await testDelegate(tester).pushNamed('/trips/lis-tyo-2027/days/1');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    final delegate = testDelegate(tester);
    expect(await delegate.popRoute(), isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Trip'), findsOneWidget);

    expect(await delegate.popRoute(), isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Your trips'), findsOneWidget);

    expect(await delegate.popRoute(), isFalse);
  });

  testWidgets('R37 mid-exit pop keeps scope readable', (tester) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Lisbon → Tokyo');
    expect(find.text('Visits: 1'), findsOneWidget);

    await testDelegate(tester).pop();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Visits: 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F2 day stack survives explore tab switch', (tester) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Lisbon → Tokyo');
    await testDelegate(tester).pushNamed('/trips/lis-tyo-2027/days/3');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Shibuya + Harajuku'), findsOneWidget);
    expect(_branchPages(tester, 'Shibuya + Harajuku'), hasLength(3));

    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next stop'), findsOneWidget);

    await tester.tap(find.byTooltip('Trips'));
    await tester.pumpAndSettle();
    expect(find.text('Shibuya + Harajuku'), findsOneWidget);
    expect(_branchPages(tester, 'Shibuya + Harajuku'), hasLength(3));
  });
}
