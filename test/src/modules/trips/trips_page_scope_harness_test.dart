import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/itinerary_day.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trip_detail.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trips_list_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/trips_page.dart';

import '../../../helpers/orbital_scope_harness.dart';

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

  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) async {
    calls++;
    if (failures > 0) {
      failures--;
      throw StateError('fake outage');
    }
    return [
      TripSummary(
        id: trips.id,
        title: trips.name,
        dateLabel: 'Sample',
        legCodes: trips.legCodes,
      ),
    ];
  }

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async =>
      throw UnimplementedError();

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async =>
      throw UnimplementedError();
}

const _lunarWeek = Trips(
  id: 'trip-001',
  name: 'Lunar Gateway Week',
  legCodes: ['LGW-1', 'LGW-2'],
);

Future<OrbitalScope> _scopeWith(TripsRepository repository) {
  return createTestOrbitalScope(
    bindings: [
      OrbitalBinding.singleton<TripsListController>(
        (i) => TripsListController(useCase: i.get<TripsUseCase>()),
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
      await tester.pumpAndSettle();

      expect(find.text('Lunar Gateway Week'), findsOneWidget);
      expect(find.text('Your trips'), findsOneWidget);
      expect(repository.calls, 1);
    });

    testWidgets('a failing injected repository shows the error, and '
        '"Try again" reloads through the same scope', (tester) async {
      final repository = _FakeTripsRepository(_lunarWeek, failures: 1);
      final scope = await _scopeWith(repository);
      addTearDown(scope.dispose);

      await pumpWithOrbitalScope(tester, scope: scope, child: _tripsPage());
      await tester.pumpAndSettle();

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
