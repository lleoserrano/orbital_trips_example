part of 'bookings_controller.dart';

sealed class BookingsState {
  const BookingsState();
}

final class BookingsInitial extends BookingsState {
  const BookingsInitial();
}

final class BookingsLoading extends BookingsState {
  const BookingsLoading();
}

final class BookingsSuccess extends BookingsState {
  const BookingsSuccess(this.data);

  final Bookings data;
}

final class BookingsError extends BookingsState {
  const BookingsError(this.message);

  final String message;
}
