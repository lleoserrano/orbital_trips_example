import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

class ProfileUseCase {
  ProfileUseCase({required this._repository});

  final ProfileRepository _repository;

  Future<Profile> call() => _repository.fetch();
}
