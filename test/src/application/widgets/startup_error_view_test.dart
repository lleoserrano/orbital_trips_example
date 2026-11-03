import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/widgets/startup_error_view.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('R30 StartupErrorView default onRetry replaces with /splash', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [
          OrbitalModule(
            path: '/err',
            onInit: (_) => throw StateError('cold start failed'),
            routes: [
              OrbitalPageRoute(
                path: '/',
                builder: (context, routeContext) => const SizedBox(),
              ),
            ],
          ),
          splashModule,
          onboardingModule,
          authModule,
        ],
        initialUri: '/err',
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pumpAndSettle();

    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('preview build · sample data'), findsOneWidget);
  });

  testWidgets('R30 StartupErrorView custom onRetry runs when tapped', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StartupErrorView(
          error: StateError('sample startup failure'),
          onRetry: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(retried, isTrue, reason: 'custom retry callback must run');
  });
}
