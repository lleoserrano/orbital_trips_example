import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/data/fixtures/fictitious_fixtures.dart';

void main() {
  test('fixtures use fictitious places and ticket codes only', () {
    final explore = FictitiousFixtures.exploreSummary();
    expect(explore.destinations, hasLength(3));
    expect(explore.destinations.first.code, 'NVA');

    final trips = FictitiousFixtures.tripsSummary();
    expect(trips.legCodes, FictitiousFixtures.tripLegCodes);

    final bookings = FictitiousFixtures.bookingsSummary();
    expect(bookings.tickets, hasLength(2));
    expect(bookings.tickets.first.id, startsWith('TK-'));
  });
}
