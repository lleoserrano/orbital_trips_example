import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/profile/domain/entities/premium_perks.dart';

void main() {
  test('C12 PremiumPerks stores lounge access label', () {
    final perks = PremiumPerks(loungeAccessLabel: 'Orbit lounge');
    expect(perks.loungeAccessLabel, 'Orbit lounge');
  });
}
