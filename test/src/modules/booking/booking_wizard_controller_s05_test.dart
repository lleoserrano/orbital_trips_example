import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'booking_test_scope.dart';

void main() {
  test('S05 late async emit after dispose does not throw', () async {
    final scope = await createBookingTestScope();
    final controller = scope.get<BookingWizardController>();
    controller.startFromSummary(
      const TripSummary(
        tripId: 'lis-tyo-2027',
        title: 'Lisbon → Tokyo',
        routeLabel: 'Orbitair QXN → QXM',
        flightNumber: 'Orbitair 1234',
        priceEurCents: 120_000,
      ),
    );
    final pending = controller.runLateFinishForTest();
    await scope.dispose();
    await pending;
    expect(controller.isDisposed, isTrue);
  });
}
