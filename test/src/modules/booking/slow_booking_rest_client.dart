import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';

/// Rest client that delays booking completion so UI blocker tests can observe
/// the blocked window.
class SlowBookingCompleteRestClient extends RestClient {
  @override
  Future<void> fakeRequest(String url) async {
    if (url.contains('bookings/complete')) {
      await Future<void>.delayed(const Duration(milliseconds: 400));
      return;
    }
    await super.fakeRequest(url);
  }
}
