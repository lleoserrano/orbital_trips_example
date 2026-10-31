import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_guard_middleware.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';

Future<OrbitalContainer> _scopeWith(AuthSessionController controller) async {
  final container = OrbitalContainer.createRoot();
  container.register(
    OrbitalBinding.singleton<AuthSessionController>((i) => controller),
  );
  await container.initialize();
  return container;
}

OrbitalRouteContext _contextFor(Uri uri, OrbitalScope scope) {
  return OrbitalRouteContext(
    uri: uri,
    path: uri.path,
    pathParams: const {},
    queryParams: uri.queryParameters,
    queryParametersAll: uri.queryParametersAll,
    fragment: uri.fragment,
    arguments: null,
    scope: scope,
  );
}

void main() {
  const middleware = AuthGuardMiddleware();

  test('redirects to /auth carrying the original destination when signed '
      'out', () async {
    final scope = await _scopeWith(AuthSessionController());
    final context = _contextFor(Uri.parse('/bookings'), scope);

    final result = middleware.run(context);

    expect(result.action, OrbitalMiddlewareAction.redirect);
    expect(result.redirectUri?.path, '/auth');
    expect(result.redirectUri?.queryParameters['redirectTo'], '/bookings');
  });

  test('continues navigation when signed in', () async {
    final scope = await _scopeWith(AuthSessionController()..login());
    final context = _contextFor(Uri.parse('/bookings'), scope);

    expect(
      middleware.run(context).action,
      OrbitalMiddlewareAction.continueNavigation,
    );
  });

  test('logout closes the in-memory session', () {
    final session = AuthSessionController()..login();
    session.logout();
    expect(session.isLoggedIn, isFalse);
  });
}
