import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/quote_request.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

import 'booking_test_scope.dart';

void main() {
  test('C06 factoryAsync QuoteRequest returns distinct instances', () async {
    final scope = await createBookingTestScope();
    scope.get<BookingWizardController>().startFromSummary(
      const TripSummary(
        tripId: 'lis-tyo-2027',
        title: 'Lisbon → Tokyo',
        routeLabel: 'Orbitair QXN → QXM',
        flightNumber: 'Orbitair 1234',
        priceEurCents: 120_000,
      ),
    );
    final first = await scope.getAsync<QuoteRequest>(
      key: const OrbitalKey('review'),
    );
    final second = await scope.getAsync<QuoteRequest>(
      key: const OrbitalKey('review'),
    );
    expect(first.instanceId, isNot(second.instanceId));
  });

  test('quote factory throws StateError when wizard has no summary', () async {
    final scope = await createBookingTestScope();
    await expectLater(
      scope.getAsync<QuoteRequest>(key: const OrbitalKey('review')),
      throwsA(isA<StateError>()),
    );
  });
}
