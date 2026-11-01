import 'package:orbital/orbital.dart';

import '../../domain/entities/itinerary_day.dart';
import '../../domain/usecases/trips_usecase.dart';

part 'itinerary_day_state.dart';

class ItineraryDayController extends OrbitalLifecycle
    with StateMixin<ItineraryDayState> {
  ItineraryDayController({required this._useCase});

  final TripsUseCase _useCase;

  Future<void> load({required String tripId, required int dayIndex}) async {
    emit(const ItineraryDayLoading());
    try {
      final day = await _useCase.fetchItineraryDay(tripId, dayIndex);
      emit(ItineraryDaySuccess(day));
    } catch (e) {
      emit(ItineraryDayError(e.toString()));
    }
  }
}
