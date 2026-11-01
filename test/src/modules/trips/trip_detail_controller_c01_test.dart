import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/data/fixtures/fictitious_fixtures.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/itinerary_day.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trip_detail.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/services/trip_currency_formatter.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trip_detail_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/itinerary_day_controller.dart';

void main() {
  test('C01 reload on same trip keeps visitCount at one', () async {
    final controller = TripDetailController(
      useCase: TripsUseCase(repository: _InstantTripsRepo()),
      eurFormatter: EurTripCurrencyFormatter(),
      jpyFormatter: JpyTripCurrencyFormatter(),
    );
    await controller.load('lis-tyo-2027');
    await controller.load('lis-tyo-2027');
    expect(controller.visitCount, 1);
    expect(controller.tripId, 'lis-tyo-2027');
    expect(TripDetailInitial(), isA<TripDetailState>());
    expect(ItineraryDayInitial(), isA<ItineraryDayState>());
  });
}

class _InstantTripsRepo implements TripsRepository {
  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) async =>
      FictitiousFixtures.allTripsSorted();

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async =>
      FictitiousFixtures.tripDetail(tripId);

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async =>
      FictitiousFixtures.itineraryDay(tripId, dayIndex);

  @override
  Future<Trips> fetch() async => FictitiousFixtures.tripsSummary();
}
