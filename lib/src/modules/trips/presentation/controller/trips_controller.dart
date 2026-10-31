import 'package:orbital/orbital.dart';

import '../../domain/entities/trips.dart';
import '../../domain/usecases/trips_usecase.dart';

part 'trips_state.dart';

class TripsController extends OrbitalLifecycle with StateMixin<TripsState> {
  TripsController({required this._useCase});

  final TripsUseCase _useCase;

  @override
  void onInit() {
    emit(const TripsInitial());
    load();
  }

  Future<void> load() async {
    emit(const TripsLoading());
    try {
      final data = await _useCase();
      emit(TripsSuccess(data));
    } catch (e) {
      emit(TripsError(e.toString()));
    }
  }
}
