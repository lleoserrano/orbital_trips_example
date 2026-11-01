import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trips_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/trips_page.dart';

import '../../../helpers/orbital_scope_harness.dart';

/// A [TripsRepository] that answers from memory and throws while
/// [failures] is positive, so tests control what the page receives.
class _FakeTripsRepository implements TripsRepository {
  _FakeTripsRepository(this.trips, {this.failures = 0});

  final Trips trips;
  int failures;
  int calls = 0;

  @override
  Future<Trips> fetch() async {
    calls++;
    if (failures > 0) {
      failures--;
      throw StateError('fake outage');
    }
    return trips;
  }
}

const _lunarWeek = Trips(
  id: 'trip-001',
  name: 'Lunar Gateway Week',
  legCodes: ['LGW-1', 'LGW-2'],
);

/// Builds a root scope wiring the real controller and use case on top of
/// [repository], mirroring the bindings of `tripsModule`.
Future<OrbitalScope> _scopeWith(TripsRepository repository) {
  return createTestOrbitalScope(
    bindings: [
      OrbitalBinding.singleton<TripsController>(
        (i) => TripsController(useCase: i.get<TripsUseCase>()),
      ),
      OrbitalBinding.lazySingleton<TripsUseCase>(
        (i) => TripsUseCase(repository: i.get<TripsRepository>()),
      ),
      OrbitalBinding.lazySingleton<TripsRepository>((i) => repository),
    ],
  );
}

Widget _tripsPage() => Builder(
  builder: (context) => tripsBuild(context, context.orbitalRouteContext),
);

void main() {
  group('Trips page under OrbitalScopeProvider', () {
    testWidgets('renders the trip name served by the injected repository', (
      tester,
    ) async {
      final repository = _FakeTripsRepository(_lunarWeek);
      final scope = await _scopeWith(repository);
      addTearDown(scope.dispose);

      await pumpWithOrbitalScope(tester, scope: scope, child: _tripsPage());

      expect(find.text('Lunar Gateway Week'), findsOneWidget);
      // The default fixture never reaches the page: data comes from the fake.
      expect(find.text('Your trips'), findsNothing);
      expect(repository.calls, 1);
    });

    testWidgets('a failing injected repository shows the error, and '
        '"Try again" reloads through the same scope', (tester) async {
      final repository = _FakeTripsRepository(_lunarWeek, failures: 1);
      final scope = await _scopeWith(repository);
      addTearDown(scope.dispose);

      await pumpWithOrbitalScope(tester, scope: scope, child: _tripsPage());

      expect(
        find.textContaining("We couldn't load your trips"),
        findsOneWidget,
      );
      expect(find.text('Lunar Gateway Week'), findsNothing);

      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();

      expect(find.text('Lunar Gateway Week'), findsOneWidget);
      expect(repository.calls, 2);
    });
  });
}
