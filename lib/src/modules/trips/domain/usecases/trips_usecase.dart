import '../entities/trips.dart';
import '../repositories/trips_repository.dart';

/// Fetches trips for the Trips tab.
class TripsUseCase {
  TripsUseCase({required this._repository});

  final TripsRepository _repository;

  Future<Trips> call() => _repository.fetch();
}
