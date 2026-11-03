import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/widgets/startup_error_view.dart';
import '../splash_startup_options.dart';

Widget splashStartupErrorBuild(
  BuildContext context,
  OrbitalRouteContext routeContext,
) {
  return StartupErrorView(
    error: StateError('Startup configuration failed (sample).'),
    onRetry: () {
      context.orbitalScope.get<SplashStartupOptions>().failStartup = false;
      context.orbitalRouterDelegate.pushReplacementNamed('/splash');
    },
  );
}
