import 'package:orbital/orbital.dart';

import '../../application/auth/auth_guard_middleware.dart';
import 'presentation/lab_page.dart';

/// Debug playground for Orbital features that are hard to reach from the
/// regular trip flows. Empty in F0: later phases add one entry per
/// experiment. Reached from the Profile tab in debug builds only.
final labModule = OrbitalModule(
  path: '/lab',
  middlewares: const [AuthGuardMiddleware()],
  routes: [OrbitalPageRoute(path: '/', builder: labBuild)],
);
