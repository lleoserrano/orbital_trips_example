import '../entities/itinerary_day.dart';
import '../entities/trip_detail.dart';
import '../entities/trips.dart';
import '../repositories/trips_repository.dart';

/// Fetches trips for the Trips tab and nested routes.
class TripsUseCase {
  TripsUseCase({required this._repository});

  final TripsRepository _repository;

  Future<List<TripSummary>> fetchAll({bool force = false}) =>
      _repository.fetchAll(force: force);

  Future<TripDetail> fetchTripDetail(String tripId) =>
      _repository.fetchTripDetail(tripId);

  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) =>
      _repository.fetchItineraryDay(tripId, dayIndex);

  Future<Trips> call() => _repository.fetch();
}
