import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/widgets/startup_error_view.dart';

void main() {
  test('resolveTripsInitialUri defaults to the splash', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(AppRouter.resolveTripsInitialUri(), Uri.parse('/splash'));
    expect(
      AppRouter.resolveTripsInitialUri(platformRouteName: '/'),
      Uri.parse('/splash'),
    );
    expect(
      AppRouter.resolveTripsInitialUri(platformRouteName: ''),
      Uri.parse('/splash'),
    );
  });

  test('resolveTripsInitialUri honours a platform deep link', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(
      AppRouter.resolveTripsInitialUri(platformRouteName: '/bookings'),
      Uri.parse('/bookings'),
    );
    expect(
      AppRouter.resolveTripsInitialUri(
        platformRouteName:
            'orbitaltrips:///tickets/OB-PASS-QXX-QXN-0312?token=s3cr3t-qr',
      ),
      Uri.parse('/tickets/OB-PASS-QXX-QXN-0312?token=s3cr3t-qr'),
    );
  });

  testWidgets('F5 AppRouter errorPageBuilder renders StartupErrorView', (
    tester,
  ) async {
    final router = AppRouter.buildTripsRouter(enableDevtoolsBridge: false);
    addTearDown(router.dispose);

    final builder = router.routingConfig.errorPageBuilder;
    expect(builder, isNotNull);

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) =>
              builder!(context, StateError('sample router error')),
        ),
      ),
    );

    expect(find.byType(StartupErrorView), findsOneWidget);
    expect(find.textContaining('sample router error'), findsOneWidget);
  });

  testWidgets(
    'resolveTripsInitialUri reads platformDispatcher.defaultRouteName',
    (tester) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue = '/bookings';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      expect(AppRouter.resolveTripsInitialUri(), Uri.parse('/bookings'));
    },
  );
}
