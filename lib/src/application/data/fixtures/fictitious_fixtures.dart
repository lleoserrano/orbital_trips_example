import '../../../modules/bookings/domain/entities/bookings.dart';
import '../../../modules/bookings/domain/entities/ticket.dart';
import '../../../modules/explore/domain/entities/destination.dart';
import '../../../modules/explore/domain/entities/explore.dart';
import '../../../modules/trips/domain/entities/itinerary_day.dart';
import '../../../modules/trips/domain/entities/trip_detail.dart';
import '../../../modules/trips/domain/entities/trips.dart';
import 'destination_fixture.dart';
import 'ticket_fixture.dart';

/// Central fictitious data for F0 — no network, no real people or companies.
abstract final class FictitiousFixtures {
  static const destinations = <DestinationFixture>[
    DestinationFixture(
      id: 'dest-qxn',
      code: 'QXN',
      displayName: 'Nova Arcadia',
      region: 'Coastal Isles',
    ),
    DestinationFixture(
      id: 'dest-qxm',
      code: 'QXM',
      displayName: 'Meridian Spires',
      region: 'Highland Belt',
    ),
    DestinationFixture(
      id: 'dest-qxx',
      code: 'QXX',
      displayName: 'Vexley Sample Port',
      region: 'Harbor District',
    ),
  ];

  static const tickets = <TicketFixture>[
    TicketFixture(
      id: 'OB-QXX-QXN-0312',
      routeLabel: 'Harbor hop',
      fromCode: 'QXX',
      toCode: 'QXN',
    ),
    TicketFixture(
      id: 'OB-QXN-QXM-1104',
      routeLabel: 'Ridge express',
      fromCode: 'QXN',
      toCode: 'QXM',
    ),
  ];

  static const tripLegCodes = ['QXX', 'QXN', 'QXM'];

  static const tripSummaries = <TripSummary>[
    TripSummary(
      id: 'qxx-qxm-2027',
      title: 'Vexley → Spires',
      dateLabel: '12–20 Mar 2027',
      legCodes: ['QXX', 'QXM'],
    ),
    TripSummary(
      id: 'trip-harbor-loop',
      title: 'Harbor loop',
      dateLabel: 'Sample week',
      legCodes: tripLegCodes,
    ),
    TripSummary(
      id: 'trip-coastal-a',
      title: 'Coastal sample A',
      dateLabel: 'Apr 2027',
      legCodes: ['QXX', 'QXN'],
    ),
    TripSummary(
      id: 'trip-coastal-b',
      title: 'Coastal sample B',
      dateLabel: 'May 2027',
      legCodes: ['QXN', 'QXM'],
    ),
    TripSummary(
      id: 'trip-coastal-c',
      title: 'Coastal sample C',
      dateLabel: 'Jun 2027',
      legCodes: ['QXM', 'QXX'],
    ),
  ];

  static List<TripSummary> allTripsSorted() {
    final copy = [...tripSummaries];
    copy.sort((a, b) => a.title.compareTo(b.title));
    return copy;
  }

  static TripDetail tripDetail(String tripId) {
    final summary = tripSummaries.firstWhere(
      (t) => t.id == tripId,
      orElse: () => tripSummaries.first,
    );
    return TripDetail(
      id: summary.id,
      title: summary.title,
      dateLabel: summary.dateLabel,
      budgetEurCents: summary.id == 'qxx-qxm-2027' ? 248000 : 120000,
      budgetJpyCents: summary.id == 'qxx-qxm-2027' ? 4120000 : 900000,
      flightNumber: summary.id == 'qxx-qxm-2027'
          ? 'Orbitair 1234'
          : 'Orbitair 9001',
      dayCount: summary.id == 'qxx-qxm-2027' ? 9 : 5,
    );
  }

  static ItineraryDay itineraryDay(String tripId, int dayIndex) {
    final detail = tripDetail(tripId);
    final index = dayIndex.clamp(1, detail.dayCount);
    final titles = switch (tripId) {
      'qxx-qxm-2027' => [
        'Arrival day',
        'Quillmere stroll',
        'Brannick + Tolvane',
        'Lumen Garden day',
        'Ossevar sample',
        'Drelmoor food crawl',
        'Free day',
        'Last shopping',
        'Departure',
      ],
      _ => List.generate(detail.dayCount, (i) => 'Day ${i + 1} plan'),
    };
    return ItineraryDay(
      tripId: tripId,
      dayIndex: index,
      title: titles[index - 1],
      activities: ['Sample activity ${index}a', 'Sample activity ${index}b'],
    );
  }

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
