import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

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
            'orbitaltrips:///tickets/OB-PASS-LIS-QXN-0312?token=s3cr3t-qr',
      ),
      Uri.parse('/tickets/OB-PASS-LIS-QXN-0312?token=s3cr3t-qr'),
    );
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
