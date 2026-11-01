/// Summary row for the trips list.
class TripSummary {
  const TripSummary({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.legCodes,
  });

  final String id;
  final String title;
  final String dateLabel;
  final List<String> legCodes;
}

/// Legacy aggregate kept for fixture helpers (headline + default leg codes).
class Trips {
  const Trips({required this.id, required this.name, required this.legCodes});

  final String id;
  final String name;
  final List<String> legCodes;
}
