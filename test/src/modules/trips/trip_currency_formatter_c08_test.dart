import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/services/flight_watcher.dart';

void main() {
  test('C08 keyed TripCurrencyFormatter EUR and JPY labels differ', () {
    final eur = EurTripCurrencyFormatter();
    final jpy = JpyTripCurrencyFormatter();
    expect(eur.format(1999), '€19.99');
    expect(jpy.format(500), '¥500');
  });
}
