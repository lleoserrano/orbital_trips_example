import 'package:flutter/cupertino.dart';

import 'src/app_cupertino.dart';
import 'src/application/logging/orbital_devtools_bootstrap.dart';
import 'src/application/widgets/friendly_error_view.dart';

void main() {
  ErrorWidget.builder = (details) => FriendlyErrorView(details: details);
  configureOrbitalDevtools();
  runApp(const OrbitalTripsCupertinoApp());
}
