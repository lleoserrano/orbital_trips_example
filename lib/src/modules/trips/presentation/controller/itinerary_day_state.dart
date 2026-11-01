part of 'itinerary_day_controller.dart';

sealed class ItineraryDayState {
  const ItineraryDayState();
}

final class ItineraryDayInitial extends ItineraryDayState {
  const ItineraryDayInitial();
}

final class ItineraryDayLoading extends ItineraryDayState {
  const ItineraryDayLoading();
}

final class ItineraryDaySuccess extends ItineraryDayState {
  const ItineraryDaySuccess(this.day);

  final ItineraryDay day;
}

final class ItineraryDayError extends ItineraryDayState {
  const ItineraryDayError(this.message);

  final String message;
}
