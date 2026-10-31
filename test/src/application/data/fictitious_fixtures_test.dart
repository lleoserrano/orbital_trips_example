import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/data/fixtures/fictitious_fixtures.dart';

void main() {
  test(
    'fixtures expose fictitious summaries with consistent leg and ticket data',
    () {
      final explore = FictitiousFixtures.exploreSummary();
      expect(explore.destinations, isNotEmpty);
      expect(explore.destinations.every((d) => d.code.length == 3), isTrue);

      final trips = FictitiousFixtures.tripsSummary();
      expect(trips.legCodes, isNotEmpty);
      expect(trips.legCodes, FictitiousFixtures.tripLegCodes);

      final bookings = FictitiousFixtures.bookingsSummary();
      expect(bookings.tickets, isNotEmpty);
      expect(bookings.tickets.every((t) => t.id.startsWith('TK-')), isTrue);
    },
  );
}
