import 'package:orbital/orbital.dart';

import '../../domain/entities/bookings.dart';
import '../../domain/usecases/bookings_usecase.dart';

part 'bookings_state.dart';

class BookingsController extends OrbitalLifecycle
    with StateMixin<BookingsState> {
  BookingsController({required this._useCase});

  final BookingsUseCase _useCase;

  @override
  void onInit() {
    emit(const BookingsInitial());
    load();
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
