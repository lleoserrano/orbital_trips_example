import 'package:orbital_trips_example/src/application/rest/rest_client.dart';

/// Fails the booking completion request with the same message the review step
/// shows when price lock fails.
class PriceLockFailureRestClient extends RestClient {
  @override
  Future<void> fakeRequest(String url) async {
    if (url.contains('bookings/complete')) {
      throw StateError('Price lock failed');
    }
    await super.fakeRequest(url);
  }
}
