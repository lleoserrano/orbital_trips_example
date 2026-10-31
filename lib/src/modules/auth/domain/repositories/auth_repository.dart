abstract interface class AuthRepository {
  /// Returns true when sign-in succeeded, false when the passcode is
  /// rejected.
  Future<bool> login({required String email, required String passcode});
}
