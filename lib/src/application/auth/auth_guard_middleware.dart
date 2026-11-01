import 'package:orbital/orbital.dart';

import 'auth_session_controller.dart';

/// Module-level guard that redirects to `/auth` when
/// [AuthSessionController.isLoggedIn] is false, carrying the original
/// destination in `redirectTo` so sign-in can return there. Attach via
/// [OrbitalModule.middlewares] once per module instead of repeating it on
/// every [OrbitalPageRoute] inside that module.
///
/// On the shell module the guard runs on the shell route, so a tab deep link
/// such as `/bookings` arrives here as the shell's own URI (`/app`). Orbital
/// keeps the tab URI as a pending shell navigation and applies it once the
/// shell mounts after sign-in, so the traveler still lands on that tab.
final class AuthGuardMiddleware extends OrbitalMiddleware {
  const AuthGuardMiddleware();

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) {
    final session = context.scope.get<AuthSessionController>();
    if (session.isLoggedIn) {
      return OrbitalMiddlewareResult.continueNavigation;
    }
    return OrbitalMiddlewareResult.redirect(
      Uri(
        path: '/auth',
        queryParameters: {'redirectTo': context.uri.toString()},
      ),
    );
  }
}
