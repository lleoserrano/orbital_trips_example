import '../../../../application/auth/auth_session_controller.dart';
import '../../../../application/rest/rest_client.dart';
import '../../domain/repositories/auth_repository.dart';

/// Fictitious sign-in: any email with the demo passcode opens an in-memory
/// session. Nothing leaves the device.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._authSession, required this._restClient});

  final AuthSessionController _authSession;
  final RestClient _restClient;

  static const String demoPasscode = '123456';

  @override
  Future<bool> login({required String email, required String passcode}) async {
    if (passcode != demoPasscode) {
      return false;
    }
    await _restClient.fakeRequest('/auth/login');
    _authSession.login();
    return true;
  }
}
