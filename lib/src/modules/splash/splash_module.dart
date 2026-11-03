import 'package:orbital/orbital.dart';

import '../../application/config/app_config.dart';
import '../../application/config/app_config_repository.dart';
import 'presentation/splash_page.dart';
import 'presentation/splash_startup_error_page.dart';
import 'presentation/widgets/splash_loading_view.dart';
import 'splash_fail_startup_middleware.dart';

/// Cold-start entry point.
///
/// [AppConfig] is a `singletonAsync` binding, so the router resolves it
/// before the splash page mounts and shows [SplashLoadingView] meanwhile
/// (async navigation with a route-level builder, which wins over the global
/// one). It is bound on the splash route rather than in `appBindings`: an
/// async root binding would hold the router's bootstrap, and Orbital 0.6.0
/// renders its not-found page until the root scope is ready.
final splashModule = OrbitalModule(
  path: '/splash',
  middlewares: [const SplashFailStartupMiddleware()],
  routes: [
    OrbitalPageRoute(path: '/startup-error', builder: splashStartupErrorBuild),
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singletonAsync<AppConfig>(
          (i) => i.get<AppConfigRepository>().fetch(),
        ),
      ],
      asyncNavigationBuilder: (context, state) => const SplashLoadingView(),
      builder: splashBuild,
    ),
  ],
);
