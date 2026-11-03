import 'package:orbital/orbital.dart';

import '../../application/logging/app_logging.dart';
import '../../application/toast/trips_toast_controller.dart';

/// Blocks `/explore/offline-map` and surfaces a toast plus structured log (R31).
final class ExploreOfflineMapMiddleware extends OrbitalMiddleware {
  const ExploreOfflineMapMiddleware();

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) {
    tripsLogger.logError(
      'trip_sync_failure',
      'Offline map sync failed for ${context.uri.path}',
    );
    tripsToastController.show(
      const TripsToast(message: 'No connection', kind: TripsToastKind.error),
    );
    return OrbitalMiddlewareResult.block(
      message: 'Offline map requires a connection.',
    );
  }
}
