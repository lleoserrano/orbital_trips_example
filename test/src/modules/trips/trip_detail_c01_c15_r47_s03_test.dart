import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_trip_list.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/itinerary_day.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trip_detail.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trips_list_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/trips_page.dart';

import '../../../helpers/orbital_scope_harness.dart';
import '../../../helpers/test_router.dart';

void main() {
  testWidgets('C01 TripDetailController eager singleton shows budgets', (
    tester,
  ) async {
    await pumpSignedInTripDetail(tester);
    expect(find.text('Visits: 1'), findsOneWidget);
    expect(find.textContaining('Budget (EUR): €'), findsOneWidget);
    expect(find.textContaining('Budget (JPY): ¥'), findsOneWidget);
  });

  testWidgets('C01 trip detail day tile opens itinerary route', (tester) async {
    await pumpSignedInTripDetail(tester);
    await tapVisible(tester, find.text('Day 3'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Shibuya + Harajuku'), findsOneWidget);
  });

  testWidgets('C15 duplicate FlightWatcher registration is handled', (
    tester,
  ) async {
    await pumpSignedInTripDetail(tester);
    await tapVisible(tester, find.text('Follow flight Orbitair 1234'));
    expect(find.textContaining('Following Orbitair 1234'), findsOneWidget);
    await tapVisible(tester, find.text('Follow flight Orbitair 1234'));
    expect(find.text('Already following Orbitair 1234'), findsOneWidget);
  });

  testWidgets('R47 View bookings switches to Bookings branch', (tester) async {
    await pumpSignedInTripDetail(tester);
    await tapVisible(tester, find.text('View bookings for this trip'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.textContaining('Linked trip: Lisbon → Spires'), findsOneWidget);
  });

  testWidgets('S03 watch rebuilds list after refresh', (tester) async {
    final repository = _RefreshVaryingTripsRepository();
    final scope = await _scopeWith(repository);
    addTearDown(scope.dispose);

    await pumpWithOrbitalScope(
      tester,
      scope: scope,
      child: Builder(
        builder: (context) => tripsBuild(context, context.orbitalRouteContext),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Initial lunar hop'), findsOneWidget);
    expect(find.text('Refreshed lunar hop'), findsNothing);

    await tester.tap(find.byTooltip('Refresh'));
    await tester.pump();
    expect(find.byType(SkeletonTripList), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Refreshed lunar hop'), findsOneWidget);
    expect(find.text('Initial lunar hop'), findsNothing);
    expect(repository.forceRefreshUsed, isTrue);
  });
}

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

class _RefreshVaryingTripsRepository implements TripsRepository {
  bool forceRefreshUsed = false;

  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) async {
    if (force) {
      forceRefreshUsed = true;
      await Future<void>.delayed(const Duration(milliseconds: 40));
      return const [
        TripSummary(
          id: 'trip-refreshed',
          title: 'Refreshed lunar hop',
          dateLabel: 'Updated',
          legCodes: ['QXN-R1'],
        ),
      ];
    }
    return const [
      TripSummary(
        id: 'trip-initial',
        title: 'Initial lunar hop',
        dateLabel: 'Sample',
        legCodes: ['QXN-I1'],
      ),
    ];
  }

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async =>
      throw UnimplementedError();

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async =>
      throw UnimplementedError();

  @override
  Future<Trips> fetch() async => throw UnimplementedError();
}
