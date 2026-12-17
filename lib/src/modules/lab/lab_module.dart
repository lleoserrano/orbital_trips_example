import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../application/auth/auth_guard_middleware.dart';
import 'presentation/lab_demo_pages.dart';
import 'presentation/lab_mini_router_page.dart';
import 'presentation/lab_page.dart';

/// Redirects between the two loop routes forever (R21).
final class LabLoopMiddleware extends OrbitalMiddleware {
  const LabLoopMiddleware(this.target);

  final String target;

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) =>
      OrbitalMiddlewareResult.redirect(Uri.parse(target));
}

/// Debug playground for Orbital features that are hard to reach from the
/// regular trip flows. Holds the demo controls, such as the Flow 6 membership
/// expiry. Reached from the Profile tab in debug builds only.
final labModule = OrbitalModule(
  path: '/lab',
  middlewares: const [AuthGuardMiddleware()],
  routes: [
    OrbitalPageRoute(path: '/', builder: labBuild),
    OrbitalPageRoute(path: '/di-errors', builder: labDiErrorsBuild),
    OrbitalPageRoute(path: '/router-state', builder: labRouterStateBuild),
    OrbitalPageRoute(
      path: '/router-state/probe',
      bindings: [
        OrbitalBinding.singleton<RouterStateProbeDep>(
          (_) => RouterStateProbeDep(),
        ),
      ],
      builder: labRouterStateProbeBuild,
    ),
    OrbitalPageRoute(path: '/redirect-loop', builder: labRedirectLoopBuild),
    OrbitalPageRoute(
      path: '/redirect-loop/a',
      middlewares: const [LabLoopMiddleware('/lab/redirect-loop/b')],
      builder: labRedirectLoopBuild,
    ),
    OrbitalPageRoute(
      path: '/redirect-loop/b',
      middlewares: const [LabLoopMiddleware('/lab/redirect-loop/a')],
      builder: labRedirectLoopBuild,
    ),
    OrbitalPageRoute(path: '/routing-config', builder: labRoutingConfigBuild),
    OrbitalPageRoute(path: '/log-console', builder: labLogConsoleBuild),
    OrbitalPageRoute(path: '/snapshot', builder: labSnapshotBuild),
    OrbitalPageRoute(path: '/mini-router', builder: labMiniRouterBuild),
    OrbitalPageRoute(path: '/nested-shell', builder: labNestedShellBuild),
  ],
);

/// Present only after "Swap config" was applied (R40).
final labSwappedModule = OrbitalModule(
  path: '/lab-swapped',
  routes: [
    OrbitalPageRoute(
      path: '/',
      builder: (context, routeContext) =>
          const Scaffold(body: Center(child: Text('Config swapped'))),
    ),
  ],
);
