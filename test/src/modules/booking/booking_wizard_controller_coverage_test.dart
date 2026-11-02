import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/quote_request.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'booking_test_scope.dart';

void main() {
  test(
    'C07 binding dispose closes OfflineQuoteCache on scope teardown',
    () async {
      final scope = await createBookingTestScope();
      final cache = scope.get<OfflineQuoteCache>();
      expect(cache.closed, isFalse);
      await scope.dispose();
      expect(cache.closed, isTrue);
    },
  );

  test('finishBooking throws when wizard is incomplete', () async {
    final scope = await createBookingTestScope();
    final controller = scope.get<BookingWizardController>();
    expect(() => controller.finishBooking(), throwsA(isA<StateError>()));
  });

  test('runLateFinishForTest emits ready when scope stays alive', () async {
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
    await controller.runLateFinishForTest();
    expect(controller.state, isA<BookingWizardReady>());
  });

  test('OfflineQuoteCache snapshot reflects cached quote', () async {
    final scope = await createBookingTestScope();
    final cache = scope.get<OfflineQuoteCache>();
    final controller = scope.get<BookingWizardController>();
    expect(cache.snapshot, isNull);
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
    controller.cacheQuote(
      QuoteRequest(tripId: 'lis-tyo-2027', priceEurCents: 120_000),
    );
    expect(cache.snapshot?.passengerName, 'Sample Traveler');
  });
}
