import '../entities/explore.dart';
import '../repositories/explore_repository.dart';

/// Fetches destinations for the Explore tab.
class ExploreUseCase {
  ExploreUseCase({required this._repository});

  final ExploreRepository _repository;

  Future<Explore> call() => _repository.fetch();
}
