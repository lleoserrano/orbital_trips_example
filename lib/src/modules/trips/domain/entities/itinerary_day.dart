/// One day in a fictitious itinerary.
class ItineraryDay {
  const ItineraryDay({
    required this.tripId,
    required this.dayIndex,
    required this.title,
    required this.activities,
  });

  final String tripId;
  final int dayIndex;
  final String title;
  final List<String> activities;
}
