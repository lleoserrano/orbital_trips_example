import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/data/fixtures/fictitious_fixtures.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/itinerary_day.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trip_detail.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/entities/trips.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/repositories/trips_repository.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/usecases/trips_usecase.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trips_list_controller.dart';

void main() {
  test('S01 TripsListController load emits loading then success', () async {
    final completer = Completer<List<TripSummary>>();
    final controller = TripsListController(
      useCase: TripsUseCase(repository: _DeferredTripsRepo(completer)),
    );
    final loadFuture = controller.load();
    expect(controller.state, isA<TripsListLoading>());
    completer.complete(FictitiousFixtures.allTripsSorted());
    await loadFuture;
    expect(controller.state, isA<TripsListSuccess>());
    expect((controller.state as TripsListSuccess).trips, isNotEmpty);
  });

  test('S01 load emits error when repository throws', () async {
    final controller = TripsListController(
      useCase: TripsUseCase(repository: _ThrowingTripsRepo()),
    );
    await controller.load();
    expect(controller.state, isA<TripsListError>());
  });

  test('S02 refresh passes force true to the repository', () async {
    final repo = _ForceTrackingRepo();
    final controller = TripsListController(
      useCase: TripsUseCase(repository: repo),
    );
    controller.emit(TripsListSuccess(FictitiousFixtures.allTripsSorted()));
    await controller.refresh();
    expect(repo.lastForce, isTrue);
    expect(controller.state, isA<TripsListSuccess>());
  });

  test('S01 selectTrip updates selected id on success state', () {
    final controller = TripsListController(
      useCase: TripsUseCase(repository: _InstantTripsRepo()),
    );
    controller.emit(
      const TripsListSuccess([
        TripSummary(id: 'a', title: 'A', dateLabel: 'd', legCodes: ['X']),
      ]),
    );
    controller.selectTrip('a');
    expect((controller.state as TripsListSuccess).selectedTripId, 'a');
  });
  test('S01 refresh emits error when repository throws', () async {
    final controller = TripsListController(
      useCase: TripsUseCase(repository: _ThrowingTripsRepo()),
    );
    controller.emit(
      const TripsListSuccess([
        TripSummary(id: 'a', title: 'A', dateLabel: 'd', legCodes: ['X']),
      ]),
    );
    await controller.refresh();
    expect(controller.state, isA<TripsListError>());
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

class _DeferredTripsRepo implements TripsRepository {
  _DeferredTripsRepo(this._completer);

  final Completer<List<TripSummary>> _completer;

  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) => _completer.future;

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async =>
      FictitiousFixtures.tripDetail(tripId);

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async =>
      FictitiousFixtures.itineraryDay(tripId, dayIndex);

  @override
  Future<Trips> fetch() async => FictitiousFixtures.tripsSummary();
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

class _ForceTrackingRepo implements TripsRepository {
  bool? lastForce;

  @override
  Future<List<TripSummary>> fetchAll({bool force = false}) async {
    lastForce = force;
    return FictitiousFixtures.allTripsSorted();
  }

  @override
  Future<TripDetail> fetchTripDetail(String tripId) async =>
      FictitiousFixtures.tripDetail(tripId);

  @override
  Future<ItineraryDay> fetchItineraryDay(String tripId, int dayIndex) async =>
      FictitiousFixtures.itineraryDay(tripId, dayIndex);

  @override
  Future<Trips> fetch() async => FictitiousFixtures.tripsSummary();
}
