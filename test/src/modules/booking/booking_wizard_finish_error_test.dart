import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'booking_test_scope.dart';
import 'delayed_throwing_booking_repository.dart';

void main() {
  test(
    'finish failure after scope dispose does not emit error state',
    () async {
      final scope = await createBookingTestScope(
        bookingRepository: DelayedThrowingBookingRepository(),
      );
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
      controller.updatePassengerName('Sample Traveler');

      final finishFuture = controller.finishBooking();
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await scope.dispose();
      try {
        await finishFuture;
      } catch (_) {}
      expect(controller.state, isA<BookingWizardFinishing>());
      expect(controller.state, isNot(isA<BookingWizardError>()));
    },
  );
}
