import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/services/trip_currency_formatter.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_module.dart';

import '../../../helpers/orbital_scope_harness.dart';

void main() {
  test(
    'C08 trips module resolves the EUR and JPY formatters by OrbitalKey',
    () async {
      final scope = await createTestOrbitalScope(
        bindings: [
          for (final binding in tripsModule.bindings)
            if (binding.valueType == TripCurrencyFormatter) binding,
        ],
      );
      addTearDown(scope.dispose);

      final eur = scope.get<TripCurrencyFormatter>(
        key: const OrbitalKey('EUR'),
      );
      final jpy = scope.get<TripCurrencyFormatter>(
        key: const OrbitalKey('JPY'),
      );

      expect(eur.format(1999), '€19.99');
      expect(jpy.format(500), '¥500');
    },
  );
}
