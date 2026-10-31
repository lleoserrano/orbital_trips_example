/// Tracks whether the traveler has completed the fictitious sign-in.
///
/// The session lives in memory only: there is no backend and nothing is
/// persisted, so every cold start begins signed out. Registered as a
/// root-level singleton in [appBindings] so it is reachable from any module
/// scope (the auth repository writes to it; [AuthGuardMiddleware] reads it).
class AuthSessionController {
  bool isLoggedIn = false;

  void login() => isLoggedIn = true;

  void logout() => isLoggedIn = false;
}

/// Single shared instance bound into [appBindings], following the same
/// global-plus-binding pattern as [appShellController].
final authSessionController = AuthSessionController();
