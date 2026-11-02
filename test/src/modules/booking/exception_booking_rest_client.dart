import 'package:orbital_trips_example/src/application/rest/rest_client.dart';

/// Fails booking completion with a non-[StateError] for Q13 coverage.
class ExceptionBookingRestClient extends RestClient {
  @override
  Future<void> fakeRequest(String url) async {
    if (url.contains('bookings/complete')) {
      throw Exception('network down');
    }
    await super.fakeRequest(url);
  }
}
