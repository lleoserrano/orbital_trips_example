import 'package:orbital/orbital.dart';

import '../../domain/usecases/auth_usecase.dart';

part 'auth_state.dart';

class AuthController extends OrbitalLifecycle with StateMixin<AuthState> {
  AuthController({required this._useCase});

  final AuthUseCase _useCase;

  @override
  void onInit() => emit(const AuthInitial());

  Future<void> login({required String email, required String passcode}) async {
    emit(const AuthLoading());
    final ok = await _useCase.login(email: email, passcode: passcode);
    if (!ok) {
      emit(const AuthError('That passcode didn\'t match. Use 123456.'));
      return;
    }
    emit(const AuthSuccess());
  }
}
