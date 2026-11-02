import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'booking_test_scope.dart';

void main() {
  test('wizard error path clears UI blocker in finally', () async {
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

    uiBlocker.show();
    try {
      await controller.failFinishForTest();
    } finally {
      uiBlocker.hide();
    }
    expect(uiBlocker.blocked, isFalse);
    expect(controller.state, isA<BookingWizardError>());
  });
}
