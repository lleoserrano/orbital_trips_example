import '../../../../application/data/fixtures/fictitious_fixtures.dart';
import '../../../../application/rest/rest_client.dart';
import '../../domain/entities/bookings.dart';
import '../../domain/repositories/bookings_repository.dart';

class BookingsRepositoryImpl implements BookingsRepository {
  BookingsRepositoryImpl({required this._restClient});

  final RestClient _restClient;

  @override
  Future<Bookings> fetch() async {
    await _restClient.fakeRequest('/bookings');
    return FictitiousFixtures.bookingsSummary();
  }
}
