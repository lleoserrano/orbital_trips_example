import 'package:orbital/orbital.dart';

import '../../domain/entities/bookings.dart';
import '../../domain/usecases/bookings_usecase.dart';
import '../../../trips/presentation/controller/trips_list_controller.dart';

part 'bookings_state.dart';

class BookingsController extends OrbitalLifecycle
    with StateMixin<BookingsState> {
  BookingsController({required this._useCase});

  final BookingsUseCase _useCase;

  String? linkedTripTitle;

  @override
  void onInit() {
    emit(const BookingsInitial());
    load();
  }

  /// Cross-tab sync with [TripsListController] (S04).
  void wireTripsList(TripsListController trips) {
    trips.listen(this, (state) {
      linkedTripTitle = switch (state) {
        TripsListSuccess(:final selectedTripId, :final trips) =>
          selectedTripId == null
              ? null
              : trips
                    .where((t) => t.id == selectedTripId)
                    .map((t) => t.title)
                    .firstOrNull,
        _ => null,
      };
      try {
        final current = this.state;
        if (current is BookingsSuccess) {
          emit(BookingsSuccess(current.data), force: true);
        }
      } on OrbitalStateNotEmittedException {
        // Bookings still bootstrapping; linkedTripTitle is enough.
      }
    }, fireImmediately: true);
  }

  Future<void> load() async {
    emit(const BookingsLoading());
    try {
      final data = await _useCase();
      emit(BookingsSuccess(data));
    } catch (e) {
      emit(BookingsError(e.toString()));
    }
  }
}
