import 'package:flutter/widgets.dart';
import 'package:orbital/orbital.dart';

import 'src/app.dart';
import 'src/application/logging/app_logging.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  enableOrbitalDevtools(
    logger: tripsLogger,
    appId: 'Orbital Trips',
    options: const OrbitalDebugOptions(maxEventHistory: 500),
  );
  runApp(const OrbitalTripsApp());
}
