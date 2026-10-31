import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

void main() {
  test('resolveTripsInitialUri defaults to onboarding', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(AppRouter.resolveTripsInitialUri(), Uri.parse('/onboarding'));
    expect(
      AppRouter.resolveTripsInitialUri(platformRouteName: '/'),
      Uri.parse('/onboarding'),
    );
    expect(
      AppRouter.resolveTripsInitialUri(platformRouteName: ''),
      Uri.parse('/onboarding'),
    );
  });

  test('resolveTripsInitialUri honours a platform deep link', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(
      AppRouter.resolveTripsInitialUri(platformRouteName: '/bookings'),
      Uri.parse('/bookings'),
    );
  });

  test(
    'tripsRouter cold-starts on onboarding when the platform route is empty',
    () {
      TestWidgetsFlutterBinding.ensureInitialized();
      expect(AppRouter.tripsRouter.initialUri, Uri.parse('/onboarding'));
    },
  );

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
