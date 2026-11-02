/// Imperative route argument for `/booking/flight` (R09).
class TripSummary {
  const TripSummary({
    required this.tripId,
    required this.title,
    required this.routeLabel,
    required this.flightNumber,
    required this.priceEurCents,
  });

  final String tripId;
  final String title;
  final String routeLabel;
  final String flightNumber;
  final int priceEurCents;
}
