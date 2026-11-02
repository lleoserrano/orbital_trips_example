import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/widgets/bottom_navigation_reselect.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

int _activeTab(WidgetTester tester) => tester
    .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
    .activeIndex;

/// The pages of the branch [Navigator] that shows [text], bottom first.
List<Page<Object?>> _branchPages(WidgetTester tester, String text) => tester
    .widget<Navigator>(
      find
          .ancestor(of: find.text(text), matching: find.byType(Navigator))
          .first,
    )
    .pages;

/// The live [ScaffoldState] of the page that shows [text].
ScaffoldState _scaffoldOf(WidgetTester tester, String text) =>
    tester.state<ScaffoldState>(
      find.ancestor(of: find.text(text), matching: find.byType(Scaffold)).first,
    );

void main() {
  late AppShellController shellController;
  late FlakyRestClient restClient;

  /// Mounts the signed-in shell on [uri]. [FlakyRestClient] answers
  /// instantly, so every tab is loaded once this returns.
  Future<OrbitalShellState> pumpShell(
    WidgetTester tester, {
    String uri = '/app',
  }) async {
    shellController = AppShellController();
    restClient = FlakyRestClient();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: uri,
        session: AuthSessionController()..login(),
        restClient: restClient,
        shellController: shellController,
      ),
    );
    await tester.pumpAndSettle();
    return shellController.currentShell!;
  }

  testWidgets('the shell has four tabs and each one switches to its own '
      'branch (R43)', (tester) async {
    final shell = await pumpShell(tester);

    expect(shell.branchCount, 4);
    expect(_activeTab(tester), 0);
    expect(find.text('Your trips'), findsOneWidget);

    const tabs = {
      'Explore': 'Find your next stop',
      'Bookings': 'Your bookings',
      'Profile': 'Avery Voyager',
      'Trips': 'Your trips',
    };
    const indexes = {'Trips': 0, 'Explore': 1, 'Bookings': 2, 'Profile': 3};
    for (final MapEntry(key: tab, value: headline) in tabs.entries) {
      await tester.tap(find.byTooltip(tab));
      await tester.pumpAndSettle();
      expect(_activeTab(tester), indexes[tab], reason: tab);
      expect(shell.activeIndex, indexes[tab], reason: tab);
      expect(find.text(headline), findsOneWidget, reason: tab);
    }
  });

  testWidgets('eager branches create every tab at mount, before any is '
      'visited, and Profile reports them (R44)', (tester) async {
    final shell = await pumpShell(tester);

    // Only Trips is on screen, yet all four branches exist and each tab's
    // controller already ran its fetch (plus Explore's weather request, C12).
    expect(_activeTab(tester), 0);
    expect(
      [for (var i = 0; i < 4; i++) shell.isBranchCreated(i)],
      [true, true, true, true],
    );
    expect(restClient.calls, 5);

    // Profile opens already loaded: no loader, no new request.
    await tester.tap(find.byTooltip('Profile'));
    await tester.pump();
    expect(find.bySemanticsLabel('Loading your profile'), findsNothing);
    expect(find.text('Tabs created: 4 of 4'), findsOneWidget);
    expect(restClient.calls, 5);
  });

  // Pins CURRENT behaviour of orbital_shell_controller.dart
  // (_bootstrapInitialBranches) at febe6f8: a pending branch deep link is
  // applied and the eager loop is skipped. This is why sign-in and the
  // splash land on `/app`, the shell's own path, instead of `/trips`.
  testWidgets('a tab deep link mounts only that branch: eagerBranches does '
      'not apply (Orbital 0.6.0 limitation)', (tester) async {
    final shell = await pumpShell(tester, uri: '/bookings');

    expect(_activeTab(tester), 2);
    expect(
      [for (var i = 0; i < 4; i++) shell.isBranchCreated(i)],
      [false, false, true, false],
    );

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Tabs created: 2 of 4'), findsOneWidget);
  });

  testWidgets('reselecting the active tab scrolls it back to the top (R45)', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.byTooltip('Bookings'));
    await tester.pumpAndSettle();

    final list = BottomNavigationReselect.bookingsScrollController;
    await tester.drag(find.text('Your bookings'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(list.offset, greaterThan(0));

    await tester.tap(find.byTooltip('Bookings'));
    await tester.pumpAndSettle();
    expect(list.offset, 0);
    expect(_activeTab(tester), 2);
  });

  testWidgets('a blocked branch link shows the switchError banner and keeps '
      'the current tab (R45)', (tester) async {
    final shell = await pumpShell(tester);
    expect(shell.switchError, isNull);
    expect(find.byType(MaterialBanner), findsNothing);

    // A stale ticket link: BookingsTicketMiddleware blocks it in the
    // Bookings branch.
    await testDelegate(tester).pushNamed('/bookings/OB-UNBOOKED-0000');
    await tester.pumpAndSettle();

    expect(shell.switchError, isA<OrbitalNavigationBlockedException>());
    expect(
      (shell.switchError! as OrbitalNavigationBlockedException).uri.path,
      '/bookings/OB-UNBOOKED-0000',
    );
    expect(
      find.text("We couldn't open that. The link may be out of date."),
      findsOneWidget,
    );
    expect(_activeTab(tester), 0);
    expect(find.text('Your trips'), findsOneWidget);

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(find.byType(MaterialBanner), findsNothing);

    // The same blocked link again is a new error, so the banner returns.
    await testDelegate(tester).pushNamed('/bookings/OB-UNBOOKED-0000');
    await tester.pumpAndSettle();
    expect(find.byType(MaterialBanner), findsOneWidget);

    // A successful switch clears it.
    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    expect(shell.switchError, isNull);
    expect(find.byType(MaterialBanner), findsNothing);
  });

  testWidgets('each tab keeps its own stack across tab switches, and Back '
      'on a ticket opened from the list pops back to that same list (R48)', (
    tester,
  ) async {
    await pumpShell(tester);

    await tester.tap(find.byTooltip('Bookings'));
    await tester.pumpAndSettle();
    final listScaffold = _scaffoldOf(tester, 'Your bookings');
    final listStack = _branchPages(tester, 'Your bookings');
    expect(listStack, hasLength(1));
    final listPage = listStack.single;
    final callsBefore = restClient.calls;
    await tester.tap(find.text('Harbor hop'));
    await tester.pumpAndSettle();
    expect(find.text('QXX → QXN'), findsOneWidget);
    expect(find.text('Ticket OB-QXX-QXN-0312'), findsOneWidget);

    // Trips is still on its root: the push stayed inside Bookings.
    await tester.tap(find.byTooltip('Trips'));
    await tester.pumpAndSettle();
    expect(_activeTab(tester), 0);
    expect(find.text('Your trips'), findsOneWidget);
    expect(find.text('Ticket OB-QXX-QXN-0312'), findsNothing);

    // Back on Bookings, the ticket is still on top of its list.
    await tester.tap(find.byTooltip('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Ticket OB-QXX-QXN-0312'), findsOneWidget);
    final stackWithTicket = _branchPages(tester, 'Ticket OB-QXX-QXN-0312');
    expect(stackWithTicket, hasLength(2));
    expect(stackWithTicket.first.key, listPage.key);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Ticket OB-QXX-QXN-0312'), findsNothing);
    expect(find.text('Your bookings'), findsOneWidget);
    expect(_activeTab(tester), 2);

    // A pop, not a replace: the list below the ticket is revealed as it was
    // (same page, same live State), and nothing fetched it again.
    expect(
      [for (final page in _branchPages(tester, 'Your bookings')) page.key],
      [listPage.key],
    );
    expect(_scaffoldOf(tester, 'Your bookings'), same(listScaffold));
    expect(restClient.calls, callsBefore);
  });
}
