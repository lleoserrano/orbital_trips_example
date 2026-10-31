import 'package:orbital/orbital.dart';

import 'auth_session_controller.dart';

/// Module-level guard that redirects to `/auth` when
/// [AuthSessionController.isLoggedIn] is false, carrying the original
/// destination in `redirectTo` so sign-in can return there. Attach via
/// [OrbitalModule.middlewares] once per module instead of repeating it on
/// every [OrbitalPageRoute] inside that module.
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
