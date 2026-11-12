import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

void main() {
  testWidgets(
    'R26 production host routes are built with tripsPageFactory timings',
    (tester) async {
      final router = AppRouter.buildTripsRouter(
        enableDevtoolsBridge: false,
        initialUri: Uri.parse('/onboarding'),
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      final route =
          ModalRoute.of(
                tester.element(
                  find.text('Every leg of the trip, in one place.'),
                ),
              )!
              as PageRouteBuilder<void>;
      expect(route.transitionDuration, const Duration(milliseconds: 320));
      expect(
        route.reverseTransitionDuration,
        const Duration(milliseconds: 220),
      );
    },
  );
}
