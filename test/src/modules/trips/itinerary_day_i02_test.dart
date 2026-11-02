import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/itinerary_day.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trip_detail.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips_usecase_marker.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/itinerary_day_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/itinerary_day_page.dart';

import '../../../helpers/orbital_scope_harness.dart';
import '../../../helpers/test_router.dart';

void main() {
  testWidgets('I02 itinerary day reads Trips module marker', (tester) async {
    await pumpSignedInTripsShell(tester);
    await openTripFromList(tester, 'Vexley → Spires');
    await testDelegate(tester).pushNamed('/trips/qxx-qxm-2027/days/3');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Brannick + Tolvane'), findsOneWidget);
    expect(find.textContaining('Trips module'), findsOneWidget);
  });

  testWidgets('I02 day page Explore switches to Explore branch', (
    tester,
  ) async {
    final shell = _RecordingShellState();
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<ItineraryDayController>(
          (i) => ItineraryDayController(
            useCase: TripsUseCase(repository: _DayTripsRepo()),
          ),
        ),
        OrbitalBinding.singleton<TripsUseCaseMarker>(
          (i) => const TripsUseCaseMarker(moduleLabel: 'Trips module'),
        ),
      ],
    );
    addTearDown(scope.dispose);
    final routeContext = OrbitalRouteContext(
      uri: Uri.parse('/trips/qxx-qxm-2027/days/3'),
      path: '/trips/qxx-qxm-2027/days/3',
      pathParams: const {'tripId': 'qxx-qxm-2027', 'dayIndex': '3'},
      queryParams: const {},
      queryParametersAll: const {},
      fragment: '',
      arguments: null,
      scope: scope,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: OrbitalShellContext(
          shell: shell,
          child: OrbitalScopeProvider(
            scope: scope,
            routeContext: routeContext,
            child: ItineraryDayPage(routeContext: routeContext),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Brannick + Tolvane'), findsOneWidget);
    await tester.tap(find.text('Explore'));
    await tester.pump();
    expect(shell.switchedToBranch, 1);
  });

  testWidgets('I02 ItineraryDayError shows message', (tester) async {
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<ItineraryDayController>(
          (i) => ItineraryDayController(
            useCase: TripsUseCase(repository: _ThrowingTripsRepo()),
          ),
        ),
        OrbitalBinding.singleton<TripsUseCaseMarker>(
          (i) => const TripsUseCaseMarker(moduleLabel: 'Trips module'),
        ),
      ],
    );
    addTearDown(scope.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: OrbitalScopeProvider(
          scope: scope,
          routeContext: OrbitalRouteContext(
            uri: Uri.parse('/trips/x/days/1'),
            path: '/trips/x/days/1',
            pathParams: const {'tripId': 'x', 'dayIndex': '1'},
            queryParams: const {},
            queryParametersAll: const {},
            fragment: '',
            arguments: null,
            scope: scope,
          ),
          child: ItineraryDayPage(
            routeContext: OrbitalRouteContext(
              uri: Uri.parse('/trips/x/days/1'),
              path: '/trips/x/days/1',
              pathParams: const {'tripId': 'x', 'dayIndex': '1'},
              queryParams: const {},
              queryParametersAll: const {},
              fragment: '',
              arguments: null,
              scope: scope,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('fail'), findsOneWidget);
  });
}

class _ThrowingTripsRepo implements TripsRepository {
  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) async =>
      throw StateError('fail');

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async =>
      throw StateError('fail');

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async =>
      throw StateError('fail');

  @override
  Future<Trips> fetch() async => throw StateError('fail');
}

class _DayTripsRepo implements TripsRepository {
  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) async => [];

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async =>
      throw UnimplementedError();

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async {
    return ItineraryDay(
      tripId: tripId,
      dayIndex: dayIndex,
      title: 'Brannick + Tolvane',
      activities: const ['Meiji Shrine walk'],
    );
  }

  @override
  Future<Trips> fetch() async => throw UnimplementedError();
}

class _RecordingShellState implements OrbitalShellState {
  int? switchedToBranch;

  @override
  int get activeIndex => 0;

  @override
  int get branchCount => 4;

  @override
  bool get isSwitching => false;

  @override
  Object? get switchError => null;

  @override
  bool isBranchCreated(int index) => true;

  @override
  Future<void> switchBranch(int index, {bool resetToRoot = false}) async {
    switchedToBranch = index;
  }

  @override
  Future<void> disposeBranches() async {}
}
