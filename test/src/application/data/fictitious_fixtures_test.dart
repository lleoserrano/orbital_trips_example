import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/data/fixtures/fictitious_fixtures.dart';

void main() {
  test(
    'fixtures expose fictitious summaries with consistent leg and ticket data',
    () {
      final explore = FictitiousFixtures.exploreSummary();
      expect(explore.destinations, isNotEmpty);
      expect(explore.destinations.every((d) => d.code.length == 3), isTrue);
      expect(
        explore.destinations.map((d) => d.code),
        containsAll(['QXN', 'QXM', 'QXX']),
      );
      expect(
        explore.destinations.every((d) => d.code.startsWith('QX')),
        isTrue,
        reason: 'destination codes stay in the unassigned QX block',
      );

      final trips = FictitiousFixtures.tripsSummary();
      expect(trips.legCodes, isNotEmpty);
      expect(trips.legCodes, FictitiousFixtures.tripLegCodes);

      final bookings = FictitiousFixtures.bookingsSummary();
      expect(bookings.tickets, isNotEmpty);
      expect(bookings.tickets.every((t) => t.id.startsWith('OB-')), isTrue);

      final fallback = FictitiousFixtures.tripDetail('unknown-trip');
      expect(fallback.id, isNotEmpty);

      final coastalDay = FictitiousFixtures.itineraryDay('trip-coastal-a', 2);
      expect(coastalDay.title, 'Day 2 plan');

      expect(FictitiousFixtures.ticketById('missing'), isNull);
      expect(
        FictitiousFixtures.ticketById('OB-QXX-QXN-0312')!.id,
        'OB-QXX-QXN-0312',
      );
    },
  );

  test('trip flights use the fictitious Orbitair designator', () {
    for (final summary in FictitiousFixtures.tripSummaries) {
      final detail = FictitiousFixtures.tripDetail(summary.id);
      expect(detail.flightNumber, matches(RegExp(r'^Orbitair \d{4}$')));
    }
  });
}
