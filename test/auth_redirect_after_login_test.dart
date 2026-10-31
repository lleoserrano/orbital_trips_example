import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';

import 'helpers/sign_in.dart';

void main() {
  testWidgets('a cold-start deep link into a tab while signed out goes '
      'through /auth and lands back on that tab', (tester) async {
    // Must be set before AppRouter.router is first read: its initialUri
    // comes from the platform's default route.
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/bookings';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    await tester.pumpWidget(const OrbitalTripsApp());
    await tester.pumpAndSettle();

    // The shell's auth guard redirected the deep link to sign-in.
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(find.byType(TripsFloatingNavBar), findsNothing);

    await signIn(tester);

    // Back on the original destination, not the default Trips tab.
    expect(find.text('Your bookings'), findsOneWidget);
    expect(find.text('Your trips'), findsNothing);
    expect(
      tester
          .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
          .activeIndex,
      2,
    );
  });
}
