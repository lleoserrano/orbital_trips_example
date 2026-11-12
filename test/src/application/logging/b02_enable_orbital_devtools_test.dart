import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/application/logging/orbital_devtools_bootstrap.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

void main() {
  test(
    'B02 configureOrbitalDevtools returns a bridge handle and releases it',
    () {
      OrbitalDebugBridge.resetForTesting();
      final handle = configureOrbitalDevtools();
      addTearDown(() {
        handle.dispose();
        OrbitalDebugBridge.resetForTesting();
      });

      expect(handle, isA<OrbitalDebugBridgeHandle>());
      expect(OrbitalDebugBridge.isEnabled, isTrue);
      expect(
        OrbitalDebugBridge.controller!.snapshot().appId,
        AppRouter.devtoolsAppId,
      );
      expect(
        identical(OrbitalDebugBridge.controller!.logger, tripsLogger),
        isTrue,
      );

      handle.dispose();
      expect(OrbitalDebugBridge.isEnabled, isFalse);
    },
  );
}
