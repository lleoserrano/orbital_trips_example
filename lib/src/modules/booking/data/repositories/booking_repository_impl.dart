import '../../../../application/rest/rest_client.dart';
import '../../domain/entities/trip_summary.dart';
import '../../domain/repositories/booking_repository.dart';

final class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl({required this._restClient});

  final RestClient _restClient;
  static var _sequence = 0;

  @override
  Future<String> completeBooking({
    required TripSummary summary,
    required String passengerName,
    required int priceEurCents,
  }) async {
    await _restClient.fakeRequest('/bookings/complete');
    _sequence++;
    return 'OB-QXN-QXM-${1100 + _sequence}';
  }
}
