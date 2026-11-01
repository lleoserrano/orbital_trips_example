import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/trips/data/repositories/trips_repository_impl.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_module.dart';

import '../../../helpers/orbital_scope_harness.dart';
import '../../../helpers/test_router.dart';

void main() {
  test(
    'C02 trips module creates TripsRepository on first read, not when the scope initializes',
    () async {
      // TripsRepositoryImpl reads RestClient in its factory, so every
      // RestClient read is one repository construction.
      var restClientReads = 0;
      final scope = await createTestOrbitalScope(
        bindings: [
          OrbitalBinding.factory<RestClient>((_) {
            restClientReads++;
            return FlakyRestClient();
          }),
          for (final binding in tripsModule.bindings)
            if (binding.valueType == TripsRepository) binding,
        ],
      );
      addTearDown(scope.dispose);

      expect(restClientReads, 0);
      expect(scope.isReady<TripsRepository>(), isFalse);

      final repository = scope.get<TripsRepository>();

      expect(restClientReads, 1);
      expect(scope.isReady<TripsRepository>(), isTrue);
      expect(scope.get<TripsRepository>(), same(repository));
      expect(restClientReads, 1);
    },
  );

  test(
    'C02 TripsRepository lazy singleton caches until force refresh',
    () async {
      final repo = TripsRepositoryImpl(restClient: FlakyRestClient());
      final first = await repo.fetchAll();
      final second = await repo.fetchAll();
      expect(identical(first, second), isTrue);
      final forced = await repo.fetchAll(force: true);
      expect(forced, isNotEmpty);
    },
  );

  test('C02 TripsUseCase legacy fetch delegates to repository', () async {
    final repo = TripsRepositoryImpl(restClient: FlakyRestClient());
    final useCase = TripsUseCase(repository: repo);
    final summary = await useCase();
    expect(summary.legCodes, isNotEmpty);
  });
}
