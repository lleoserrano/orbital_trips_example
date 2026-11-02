import 'package:orbital_trips_example/src/application/rest/rest_client.dart';

/// Delays booking completion so controller generation guards (S05) can be
/// exercised under [FakeAsync].
class SlowFinishBookingRestClient extends RestClient {
  @override
  Future<void> fakeRequest(String url) async {
    if (url.contains('bookings/complete')) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return;
    }
    await super.fakeRequest(url);
  }
}

/// Longer delay for dispose-during-finish tests (Q07).
class VerySlowFinishBookingRestClient extends RestClient {
  @override
  Future<void> fakeRequest(String url) async {
    if (url.contains('bookings/complete')) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      return;
    }
    await super.fakeRequest(url);
  }
}
