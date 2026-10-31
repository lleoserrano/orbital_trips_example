import '../../../../application/data/fixtures/fictitious_fixtures.dart';
import '../../../../application/rest/rest_client.dart';
import '../../domain/entities/trips.dart';
import '../../domain/repositories/trips_repository.dart';

class TripsRepositoryImpl implements TripsRepository {
  TripsRepositoryImpl({required this._restClient});

  final RestClient _restClient;

  @override
  Future<Trips> fetch() async {
    await _restClient.fakeRequest('/trips');
    return FictitiousFixtures.tripsSummary();
  }
}
