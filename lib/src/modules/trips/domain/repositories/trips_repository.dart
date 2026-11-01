import '../entities/itinerary_day.dart';
import '../entities/trip_detail.dart';
import '../entities/trips.dart';

/// Loads fictitious trip data for the Trips tab and nested routes.
abstract interface class TripsRepository {
  Future<List<TripSummary>> fetchAll({bool force = false});

  Future<TripDetail> fetchTripDetail(String tripId);

  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex);

  /// Legacy single aggregate (fixtures/tests).
  Future<Trips> fetch();
}
