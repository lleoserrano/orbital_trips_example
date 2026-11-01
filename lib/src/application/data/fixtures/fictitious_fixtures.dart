import '../../../modules/bookings/domain/entities/bookings.dart';
import '../../../modules/bookings/domain/entities/ticket.dart';
import '../../../modules/explore/domain/entities/destination.dart';
import '../../../modules/explore/domain/entities/explore.dart';
import '../../../modules/trips/domain/entities/trips.dart';
import 'destination_fixture.dart';
import 'ticket_fixture.dart';

/// Central fictitious data for F0 — no network, no real people or companies.
abstract final class FictitiousFixtures {
  static const destinations = <DestinationFixture>[
    DestinationFixture(
      id: 'dest-nva',
      code: 'NVA',
      displayName: 'Nova Arcadia',
      region: 'Coastal Isles',
    ),
    DestinationFixture(
      id: 'dest-mer',
      code: 'MER',
      displayName: 'Meridian Spires',
      region: 'Highland Belt',
    ),
    DestinationFixture(
      id: 'dest-lis',
      code: 'LIS',
      displayName: 'Lisbon Sample Port',
      region: 'Harbor District',
    ),
  ];

  static const tickets = <TicketFixture>[
    TicketFixture(
      id: 'TK-LIS-NVA-0312',
      routeLabel: 'Harbor hop',
      fromCode: 'LIS',
      toCode: 'NVA',
    ),
    TicketFixture(
      id: 'TK-NVA-MER-1104',
      routeLabel: 'Ridge express',
      fromCode: 'NVA',
      toCode: 'MER',
    ),
  ];

  static const tripLegCodes = ['LIS', 'NVA', 'MER'];

  static Explore exploreSummary() {
    return Explore(
      id: 'explore-1',
      name: 'Find your next stop',
      destinations: destinations
          .map(
            (d) => Destination(
              id: d.id,
              code: d.code,
              displayName: d.displayName,
              region: d.region,
            ),
          )
          .toList(growable: false),
    );
  }

  static Trips tripsSummary() {
    return const Trips(
      id: 'trip-harbor-loop',
      name: 'Your trips',
      legCodes: tripLegCodes,
    );
  }

  static Bookings bookingsSummary() {
    return Bookings(
      id: 'bookings-1',
      name: 'Your bookings',
      tickets: tickets
          .map(
            (t) => Ticket(
              id: t.id,
              routeLabel: t.routeLabel,
              fromCode: t.fromCode,
              toCode: t.toCode,
            ),
          )
          .toList(growable: false),
    );
  }

  /// The booked ticket with [id], or null when no booking holds it.
  static Ticket? ticketById(String id) {
    for (final ticket in bookingsSummary().tickets) {
      if (ticket.id == id) {
        return ticket;
      }
    }
    return null;
  }
}
