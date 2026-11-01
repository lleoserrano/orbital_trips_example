/// Fictitious trip detail shown on `/trips/:tripId`.
class TripDetail {
  const TripDetail({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.budgetEurCents,
    required this.budgetJpyCents,
    required this.flightNumber,
    required this.dayCount,
  });

  final String id;
  final String title;
  final String dateLabel;
  final int budgetEurCents;
  final int budgetJpyCents;
  final String flightNumber;
  final int dayCount;
}
