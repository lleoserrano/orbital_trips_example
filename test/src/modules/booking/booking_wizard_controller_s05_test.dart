import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

void main() {
  test('S05 late async emit after dispose does not throw', () {
    fakeAsync((async) {
      final root = OrbitalContainer.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      root.register(OrbitalBinding.singleton<RestClient>((_) => RestClient()));
      for (final binding in bookingModule.bindings) {
        root.register(binding);
      }

      root.initialize();
      async.flushMicrotasks();
      final controller = root.get<BookingWizardController>()
        ..startFromSummary(
          const TripSummary(
            tripId: 'lis-tyo-2027',
            title: 'Lisbon → Tokyo',
            routeLabel: 'Orbitair QXN → QXM',
            flightNumber: 'Orbitair 1234',
            priceEurCents: 120_000,
          ),
        );

      final first = controller.runLateFinishForTest();
      async.elapse(const Duration(milliseconds: 49));
      controller.runLateFinishForTest();
      async.elapse(const Duration(milliseconds: 1));
      expect(controller.state, isA<BookingWizardFinishing>());
      first.then((_) {});
      async.flushMicrotasks();
      expect(controller.state, isNot(isA<BookingWizardReady>()));

      root.dispose();
      async.flushMicrotasks();
      expect(controller.isDisposed, isTrue);
    });
  });
}
