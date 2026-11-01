import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/trips/data/repositories/trips_repository_impl.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';

import '../../../helpers/test_router.dart';

void main() {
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
