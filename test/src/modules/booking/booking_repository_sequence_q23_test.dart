import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/booking/data/repositories/booking_repository_impl.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';

void main() {
  test('Q23 booking ids are sequenced per repository instance', () async {
    const summary = TripSummary(
      tripId: 'qxx-qxm-2027',
      title: 'Vexley → Spires',
      routeLabel: 'Orbitair QXN → QXM',
      flightNumber: 'Orbitair 1234',
      priceEurCents: 120_000,
    );
    const passenger = 'Sample Traveler';
    const priceEurCents = 120_000;

    final repoA = BookingRepositoryImpl(restClient: RestClient());
    final repoB = BookingRepositoryImpl(restClient: RestClient());

    final idA1 = await repoA.completeBooking(
      summary: summary,
      passengerName: passenger,
      priceEurCents: priceEurCents,
    );
    final idB1 = await repoB.completeBooking(
      summary: summary,
      passengerName: passenger,
      priceEurCents: priceEurCents,
    );

    expect(
      idA1,
      'OB-QXN-QXM-1101',
      reason: 'first booking on repo A starts sequence at 1101',
    );
    expect(
      idB1,
      'OB-QXN-QXM-1101',
      reason:
          'first booking on a fresh repo B must also be 1101 '
          '(sequence is per instance, not shared)',
    );

    final idA2 = await repoA.completeBooking(
      summary: summary,
      passengerName: passenger,
      priceEurCents: priceEurCents,
    );
    final idB2 = await repoB.completeBooking(
      summary: summary,
      passengerName: passenger,
      priceEurCents: priceEurCents,
    );

    expect(idA2, 'OB-QXN-QXM-1102');
    expect(
      idB2,
      'OB-QXN-QXM-1102',
      reason: 'second booking on repo B must be 1102, not a global third id',
    );
  });
}
