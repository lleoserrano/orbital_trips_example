// ignore_for_file: experimental_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/widgets/trips_page_factory.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/sign_in.dart';

int _selectedTab(WidgetTester tester) => tester
    .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
    .activeIndex;

void main() {
  test('the shell guards once and gives every branch the tab factory', () {
    expect(tripsShellModule.middlewares, hasLength(1));
    final shell = tripsShellModule.routes.single as OrbitalShellRoute;
    expect(shell.pageFactory, same(tripsTabPageFactory));
    expect(shell.branches.map((m) => m.path), [
      '/trips',
      '/explore',
      '/bookings',
      '/profile',
    ]);
  });

  // AppRouter.router is a `static final` shared by every testWidgets block in
  // this file, so the whole flow is walked in a single continuous test.
  testWidgets('branches stay alive across tab switches and are torn down on '
      'sign-out', (tester) async {
    await tester.pumpWidget(const OrbitalTripsApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await signIn(tester);

    expect(_selectedTab(tester), 0);
    expect(appShellController.currentShell, isNotNull);

    // First visit to Explore runs its controller's fake fetch.
    await tester.tap(find.byTooltip('Explore'));
    await tester.pump();
    expect(find.bySemanticsLabel('Loading destinations'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Find your next stop'), findsOneWidget);
    expect(_selectedTab(tester), 1);

    // Round trip through Trips: the Explore branch lives on in the shell's
    // IndexedStack, so it is back instantly with no second fetch.
    await tester.tap(find.byTooltip('Trips'));
    await tester.pumpAndSettle();
    expect(find.text('Your trips'), findsOneWidget);
    await tester.tap(find.byTooltip('Explore'));
    await tester.pump();
    expect(find.bySemanticsLabel('Loading destinations'), findsNothing);
    expect(find.text('Find your next stop'), findsOneWidget);

    // Reselecting the active tab resets it to its root and keeps it active.
    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    expect(_selectedTab(tester), 1);
    expect(find.text('Find your next stop'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(appShellController.currentShell, isNull);

    // Signing back in mounts fresh branches: Explore fetches again.
    await signIn(tester);
    expect(find.text('Your trips'), findsOneWidget);
    await tester.tap(find.byTooltip('Explore'));
    await tester.pump();
    expect(find.bySemanticsLabel('Loading destinations'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
