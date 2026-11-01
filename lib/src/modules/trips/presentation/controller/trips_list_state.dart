part of 'trips_list_controller.dart';

sealed class TripsListState {
  const TripsListState();
}

final class TripsListInitial extends TripsListState {
  const TripsListInitial();
}

final class TripsListLoading extends TripsListState {
  const TripsListLoading();
}

final class TripsListSuccess extends TripsListState {
  const TripsListSuccess(this.trips, {this.selectedTripId});

  final List<TripSummary> trips;
  final String? selectedTripId;
}

final class TripsListError extends TripsListState {
  const TripsListError(this.message);

  final String message;
}
