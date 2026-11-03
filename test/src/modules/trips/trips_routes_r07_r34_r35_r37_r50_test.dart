import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/itinerary_day_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/itinerary_day_page.dart';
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
    await openTripFromList(tester, 'Vexley → Spires');
    await testDelegate(tester).pushNamed('/trips/qxx-qxm-2027/days/3');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Brannick + Tolvane'), findsOneWidget);
  });

  testWidgets('R35 opening four trips retains exactly three page scopes', (
    tester,
  ) async {
    final shellController = AppShellController();
    await pumpSignedInTripsShell(tester, shellController: shellController);

    for (final title in [
      'Coastal sample A',
      'Coastal sample B',
      'Coastal sample C',
      'Vexley → Spires',
    ]) {
      await openTripFromList(tester, title);
      await popTripDetailFromAppBar(tester);
    }

    expect(retainedTripsPageScopeKeys(shellController), {
      'trip:trip-coastal-b',
      'trip:trip-coastal-c',
      'trip:qxx-qxm-2027',
    });
  });

  testWidgets('R35 persistent trip scope reuses controller after pop', (
    tester,
  ) async {
    final shellController = AppShellController();
    await pumpSignedInTripsShell(tester, shellController: shellController);

    await openTripFromList(tester, 'Vexley → Spires');
    final firstController = visibleTripDetailController(tester);
    await popTripDetailFromAppBar(tester);
    expect(
      retainedTripsPageScopeKeys(shellController),
      contains('trip:qxx-qxm-2027'),
    );

    await openTripFromList(tester, 'Vexley → Spires');
    final secondController = visibleTripDetailController(tester);
    expect(identical(firstController, secondController), isTrue);
    expect(find.text('Visits: 1'), findsOneWidget);
  });

  testWidgets('R35 persistent scope keys differ per trip route', (
    tester,
  ) async {
    final shellController = AppShellController();
    await pumpSignedInTripsShell(tester, shellController: shellController);

    await openTripFromList(tester, 'Vexley → Spires');
    final vexleyController = visibleTripDetailController(tester);
    await popTripDetailFromAppBar(tester);
    await openTripFromList(tester, 'Coastal sample A');
    final coastalController = visibleTripDetailController(tester);
    expect(identical(vexleyController, coastalController), isFalse);
    await popTripDetailFromAppBar(tester);
    expect(
      retainedTripsPageScopeKeys(shellController),
      containsAll(['trip:qxx-qxm-2027', 'trip:trip-coastal-a']),
    );
  });

  testWidgets('R50 popRoute pops day then detail then list', (tester) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Vexley → Spires');
    await testDelegate(tester).pushNamed('/trips/qxx-qxm-2027/days/1');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    final delegate = testDelegate(tester);
    var pop = delegate.popRoute();
    await tester.pump();
    expect(await pop, isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Trip'), findsOneWidget);

    pop = delegate.popRoute();
    await tester.pump();
    expect(await pop, isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('Your trips'), findsOneWidget);

    Future<bool> finishLastPop = Future.value(false);
    for (var attempt = 0; attempt < 5; attempt++) {
      final lastPop = delegate.popRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      if (find.text('Exit Orbital Trips?').evaluate().isNotEmpty) {
        finishLastPop = lastPop;
        break;
      }
      await lastPop;
    }
    expect(find.text('Exit Orbital Trips?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await finishLastPop, isTrue);
  });

  testWidgets('R37 mid-exit pop keeps scope readable', (tester) async {
    await pumpSignedInTripsShell(tester, disableAnimations: false);
    addTearDown(() => restoreTestAnimationMode(tester));
    await openTripFromList(tester, 'Vexley → Spires');
    final controllerBeforePop = visibleTripDetailController(tester);
    expect(find.text('Visits: 1'), findsOneWidget);

    await startPopTripDetailFromAppBar(tester);
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Visits: 1'), findsOneWidget);
    expect(visibleTripDetailController(tester), same(controllerBeforePop));
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
    expect(find.text('Visits: 1'), findsNothing);
    expect(find.text('Your trips'), findsOneWidget);
  });

  testWidgets('R37 mid-exit pop of a non-persistent day page keeps its scope '
      'alive until the exit animation ends, then disposes it', (tester) async {
    await pumpSignedInTripsShell(tester, disableAnimations: false);
    addTearDown(() => restoreTestAnimationMode(tester));
    await openTripFromList(tester, 'Vexley → Spires');
    await testDelegate(tester).pushNamed('/trips/qxx-qxm-2027/days/3');
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Brannick + Tolvane'), findsOneWidget);
    final dayPage = find.byType(ItineraryDayPage);
    final scope = tester.widget<ItineraryDayPage>(dayPage).routeContext.scope;
    final controller = tester
        .element(dayPage)
        .getOrbital<ItineraryDayController>();

    await tester.tap(
      find.descendant(of: dayPage, matching: find.byType(BackButton)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(
      find.text('Brannick + Tolvane'),
      findsOneWidget,
      reason: 'the day page must still be animating out',
    );
    expect(
      scope.isDisposed,
      isFalse,
      reason: 'page scope must outlive the exit animation',
    );
    expect(controller.isDisposed, isFalse);
    expect(tester.takeException(), isNull);

    await tester.pumpAndSettle();
    expect(find.text('Brannick + Tolvane'), findsNothing);
    expect(find.text('Visits: 1'), findsOneWidget);
    expect(
      scope.isDisposed,
      isTrue,
      reason: 'a non-persistent page scope is released once its exit ends',
    );
    expect(controller.isDisposed, isTrue);
  });

  testWidgets('F2 day stack survives explore tab switch', (tester) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Vexley → Spires');
    await testDelegate(tester).pushNamed('/trips/qxx-qxm-2027/days/3');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Brannick + Tolvane'), findsOneWidget);
    expect(_branchPages(tester, 'Brannick + Tolvane'), hasLength(3));

    await tapItineraryDayExplore(tester);
    await tester.pumpAndSettle();
    expect(find.text('Find your next stop'), findsOneWidget);

    await tester.tap(find.byTooltip('Trips'));
    await tester.pumpAndSettle();
    expect(find.text('Brannick + Tolvane'), findsOneWidget);
    expect(_branchPages(tester, 'Brannick + Tolvane'), hasLength(3));
  });
}
