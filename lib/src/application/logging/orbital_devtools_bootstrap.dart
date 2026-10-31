import 'package:orbital/orbital.dart';

import '../router/app_router.dart';
import 'app_logging.dart';

/// Production DevTools wiring shared by [main] and integration tests.
OrbitalDebugBridgeHandle configureOrbitalDevtools() {
  return enableOrbitalDevtools(
    logger: tripsLogger,
    appId: AppRouter.devtoolsAppId,
    options: const OrbitalDebugOptions(maxEventHistory: 500),
  );
}
