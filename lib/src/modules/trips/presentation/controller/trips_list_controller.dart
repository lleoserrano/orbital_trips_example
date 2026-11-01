import 'package:orbital/orbital.dart';

import '../../domain/entities/trips.dart';
import '../../domain/usecases/trips_usecase.dart';

part 'trips_list_state.dart';

/// Trips tab list (S01/S02/S03).
class TripsListController extends OrbitalLifecycle
    with StateMixin<TripsListState> {
  TripsListController({required this._useCase});

  final TripsUseCase _useCase;

  @override
  void onInit() {
    emit(const TripsListInitial());
    load();
  }

  Future<void> load() async {
    emit(const TripsListLoading());
    try {
      final trips = await _useCase.fetchAll();
      emit(TripsListSuccess(trips));
    } catch (e) {
      emit(TripsListError(e.toString()));
    }
  }

  /// Pull-to-refresh / toolbar refresh (S02 `force: true`).
  Future<void> refresh() async {
    emit(const TripsListLoading());
    try {
      final trips = await _useCase.fetchAll(force: true);
      emit(TripsListSuccess(trips), force: true);
    } catch (e) {
      emit(TripsListError(e.toString()), force: true);
    }
  }

  void selectTrip(String tripId) {
    final current = state;
    if (current is TripsListSuccess) {
      emit(TripsListSuccess(current.trips, selectedTripId: tripId));
    }
  }
}

/// Backwards-compatible alias for older tests/imports.
typedef TripsController = TripsListController;

typedef TripsState = TripsListState;
typedef TripsInitial = TripsListInitial;
typedef TripsLoading = TripsListLoading;
typedef TripsSuccess = TripsListSuccess;
typedef TripsError = TripsListError;
