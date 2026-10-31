part of 'trips_controller.dart';

sealed class TripsState {
  const TripsState();
}

final class TripsInitial extends TripsState {
  const TripsInitial();
}

final class TripsLoading extends TripsState {
  const TripsLoading();
}

final class TripsSuccess extends TripsState {
  const TripsSuccess(this.data);

  final Trips data;
}

final class TripsError extends TripsState {
  const TripsError(this.message);

  final String message;
}
