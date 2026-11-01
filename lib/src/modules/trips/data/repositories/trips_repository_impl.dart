import '../../../../application/data/fixtures/fictitious_fixtures.dart';
import '../../../../application/rest/rest_client.dart';
import '../../domain/entities/itinerary_day.dart';
import '../../domain/entities/trip_detail.dart';
import '../../domain/entities/trips.dart';
import '../../domain/repositories/trips_repository.dart';

class TripsRepositoryImpl implements TripsRepository {
  TripsRepositoryImpl({required this._restClient});

  final RestClient _restClient;
  List<TripSummary>? _cache;

  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) async {
    if (!force && _cache != null) {
      return _cache!;
    }
    await _restClient.fakeRequest('/trips');
    _cache = FictitiousFixtures.allTripsSorted();
    return _cache!;
  }

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async {
    await _restClient.fakeRequest('/trips/$tripId');
    return FictitiousFixtures.tripDetail(tripId);
  }

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async {
    await _restClient.fakeRequest('/trips/$tripId/days/$dayIndex');
    return FictitiousFixtures.itineraryDay(tripId, dayIndex);
  }

  @override
  Future<Trips> fetch() async {
    await _restClient.fakeRequest('/trips');
    return FictitiousFixtures.tripsSummary();
  }
}
