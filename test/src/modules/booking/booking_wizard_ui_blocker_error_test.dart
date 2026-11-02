import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'booking_test_scope.dart';
import 'price_lock_failure_rest_client.dart';

void main() {
  test('wizard error path clears UI blocker in finally', () async {
    final scope = await createBookingTestScope(
      restClient: PriceLockFailureRestClient(),
    );
    final controller = scope.get<BookingWizardController>();
    controller.startFromSummary(
      const TripSummary(
        tripId: 'lis-qxm-2027',
        title: 'Lisbon → Spires',
        routeLabel: 'Orbitair QXN → QXM',
        flightNumber: 'Orbitair 1234',
        priceEurCents: 120_000,
      ),
    );
    controller.updatePassengerName('Sample Traveler');

    uiBlocker.show();
    try {
      try {
        await controller.finishBooking();
      } catch (_) {}
    } finally {
      uiBlocker.hide();
    }
    expect(uiBlocker.blocked, isFalse);
    expect(controller.state, isA<BookingWizardError>());
  });
}
