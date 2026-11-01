import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/shell/shell_peer_controllers.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/services/weather_service.dart';
import 'package:orbital_trips_example/src/modules/profile/domain/entities/premium_perks.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/services/flight_watcher.dart';

void main() {
  test('ShellPeerControllers resetForTesting clears wiring', () {
    final peer = ShellPeerControllers();
    peer.resetForTesting();
    expect(peer.tripsList, isNull);
  });

  test('C12 WeatherService summaryFor returns fictitious copy', () async {
    const service = WeatherService();
    expect(await service.summaryFor('dest-nva'), contains('dest-nva'));
  });

  test('C12 PremiumPerks entity holds lounge label', () {
    const perks = PremiumPerks(loungeAccessLabel: 'Sample lounge');
    expect(perks.loungeAccessLabel, 'Sample lounge');
  });

  test('C13 FlightWatcher follow toggles state', () {
    final watcher = FlightWatcher(flightNumber: 'Orbitair 1234');
    watcher.follow();
    expect(watcher.following, isTrue);
  });
}
