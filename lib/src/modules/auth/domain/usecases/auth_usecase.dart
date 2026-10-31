import '../repositories/auth_repository.dart';

/// Validates fictitious sign-in credentials.
class AuthUseCase {
  AuthUseCase({required AuthRepository repository}) : _repo = repository;
  final AuthRepository _repo;

  Future<bool> login({required String email, required String passcode}) =>
      _repo.login(email: email, passcode: passcode);
}
