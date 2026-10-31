import '../entities/bookings.dart';
import '../repositories/bookings_repository.dart';

/// Fetches bookings for the Bookings tab.
class BookingsUseCase {
  BookingsUseCase({required this._repository});

  final BookingsRepository _repository;

  Future<Bookings> call() => _repository.fetch();
}
