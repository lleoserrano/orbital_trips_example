import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/itinerary_day.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trip_detail.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/services/trip_currency_formatter.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trip_detail_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/trip_detail_page.dart';

import '../../../helpers/orbital_scope_harness.dart';

void main() {
  testWidgets('C01 TripDetailError renders message', (tester) async {
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<TripDetailController>(
          (i) => TripDetailController(
            useCase: TripsUseCase(repository: _ThrowingTripsRepo()),
            eurFormatter: EurTripCurrencyFormatter(),
            jpyFormatter: JpyTripCurrencyFormatter(),
          ),
        ),
      ],
    );
    addTearDown(scope.dispose);
    final routeContext = OrbitalRouteContext(
      uri: Uri.parse('/trips/x'),
      path: '/trips/x',
      pathParams: const {'tripId': 'x'},
      queryParams: const {},
      queryParametersAll: const {},
      fragment: '',
      arguments: null,
      scope: scope,
    );
    await pumpWithOrbitalScope(
      tester,
      scope: scope,
      routeContext: routeContext,
      child: TripDetailPage(routeContext: routeContext),
    );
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
