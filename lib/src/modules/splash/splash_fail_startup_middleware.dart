import 'package:orbital/orbital.dart';

import 'splash_startup_options.dart';

/// Reads `failStartup` from `/splash` query params and routes to the error page.
final class SplashFailStartupMiddleware extends OrbitalMiddleware {
  const SplashFailStartupMiddleware();

  static bool _queryFlag(Map<String, String> query) {
    final value = query['failStartup'];
    return value == '1' || value == 'true';
  }

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) {
    final options = context.scope.get<SplashStartupOptions>();
    if (context.queryParams.containsKey('failStartup')) {
      options.failStartup = _queryFlag(context.queryParams);
    }
    if (options.failStartup && !context.uri.path.endsWith('/startup-error')) {
      return OrbitalMiddlewareResult.redirect(
        Uri.parse('/splash/startup-error'),
      );
    }
    return OrbitalMiddlewareResult.continueNavigation;
  }
}
