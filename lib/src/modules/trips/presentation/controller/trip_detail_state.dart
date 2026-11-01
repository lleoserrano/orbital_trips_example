part of 'trip_detail_controller.dart';

sealed class TripDetailState {
  const TripDetailState();
}

final class TripDetailInitial extends TripDetailState {
  const TripDetailInitial();
}

final class TripDetailLoading extends TripDetailState {
  const TripDetailLoading();
}

final class TripDetailSuccess extends TripDetailState {
  const TripDetailSuccess(this.detail);

  final TripDetail detail;
}

final class TripDetailError extends TripDetailState {
  const TripDetailError(this.message);

  final String message;
}
