import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'slow_finish_booking_rest_client.dart';

void main() {
  test('S05 late async emit after dispose does not throw', () {
    fakeAsync((async) {
      final root = OrbitalContainer.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      root.register(
        OrbitalBinding.singleton<RestClient>(
          (_) => SlowFinishBookingRestClient(),
        ),
      );
      for (final binding in bookingModule.bindings) {
        root.register(binding);
      }

      root.initialize();
      async.flushMicrotasks();
      final controller = root.get<BookingWizardController>()
        ..startFromSummary(
          const TripSummary(
            tripId: 'qxx-qxm-2027',
            title: 'Vexley → Spires',
            routeLabel: 'Orbitair QXN → QXM',
            flightNumber: 'Orbitair 1234',
            priceEurCents: 120_000,
          ),
        )
        ..updatePassengerName('Sample Traveler');

      final first = controller.finishBooking();
      async.elapse(const Duration(milliseconds: 49));
      controller.finishBooking();
      async.elapse(const Duration(milliseconds: 1));
      expect(controller.state, isA<BookingWizardFinishing>());
      first.then((_) {});
      async.flushMicrotasks();
      expect(controller.state, isNot(isA<BookingWizardReady>()));

      root.dispose();
      async.elapse(const Duration(milliseconds: 50));
      async.flushMicrotasks();
      expect(controller.isDisposed, isTrue);
    });
  });
}
