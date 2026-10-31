/// Simulates network latency for fixture-backed repositories.
class RestClient {
  Future<void> fakeRequest(String url) async {
    await Future.delayed(const Duration(seconds: 2));
  }
}
