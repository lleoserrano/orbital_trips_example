/// Sample weather line for explore (async binding readiness C12).
class WeatherService {
  const WeatherService();

  Future<String> summaryFor(String destinationId) async {
    return 'Sample weather for $destinationId — mild and breezy.';
  }
}
