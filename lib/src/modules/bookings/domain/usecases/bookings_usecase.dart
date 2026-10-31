import '../entities/bookings.dart';
import '../repositories/bookings_repository.dart';

class BookingsUseCase {
  BookingsUseCase({required this._repository});

  final BookingsRepository _repository;

  Future<Bookings> call() => _repository.fetch();
}
