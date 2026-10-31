import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

/// Fetches the signed-in user's profile.
class ProfileUseCase {
  ProfileUseCase({required this._repository});

  final ProfileRepository _repository;

  Future<Profile> call() => _repository.fetch();
}
