import 'package:orbital/orbital.dart';

import '../../domain/entities/trip_detail.dart';
import '../../domain/services/trip_currency_formatter.dart';
import '../../domain/usecases/trips_usecase.dart';

part 'trip_detail_state.dart';

class TripDetailController extends OrbitalLifecycle
    with StateMixin<TripDetailState> {
  TripDetailController({
    required this._useCase,
    required this._eurFormatter,
    required this._jpyFormatter,
  });

  final TripsUseCase _useCase;
  final TripCurrencyFormatter _eurFormatter;
  final TripCurrencyFormatter _jpyFormatter;

  int visitCount = 0;
  String? _tripId;

  String? get tripId => _tripId;

  @override
  void onInit() {}

  String formatEur(int cents) => _eurFormatter.format(cents);

  String formatJpy(int cents) => _jpyFormatter.format(cents);

  Future<void> load(String tripId) async {
    if (_tripId == null) {
      visitCount = 1;
    }
    _tripId = tripId;
    emit(const TripDetailLoading());
    try {
      final detail = await _useCase.fetchTripDetail(tripId);
      emit(TripDetailSuccess(detail));
    } catch (e) {
      emit(TripDetailError(e.toString()));
    }
  }
}
