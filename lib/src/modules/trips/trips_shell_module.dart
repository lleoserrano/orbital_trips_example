// ignore_for_file: experimental_member_use
import 'package:orbital/orbital.dart';

import '../../application/auth/auth_guard_middleware.dart';
import '../../application/widgets/trips_page_factory.dart';
import '../bookings/bookings_module.dart';
import '../explore/explore_module.dart';
import '../profile/profile_module.dart';
import 'presentation/trips_shell_page.dart';
import 'trips_module.dart';

/// The shell route hosts the persistent bottom navigation over the four tab
/// branches. Each branch owns an independent navigation stack kept alive in
/// an `IndexedStack`, so switching tabs never re-runs a branch's `onInit`.
///
/// `eagerBranches: true` creates all four branch engines (and their module
/// scopes) when the shell mounts, so every tab starts loading at sign-in and
/// the first visit to a tab is instant. Profile shows how many were created.
///
/// [AuthGuardMiddleware] lives here — once, at the shell level, before the
/// shell mounts — instead of on every branch: a guard redirecting out of a
/// branch mid-switch would otherwise navigate away from the shell the moment
/// any tab is touched.
final tripsShellModule = OrbitalModule(
  path: '/app',
  middlewares: [const AuthGuardMiddleware()],
  routes: [
    OrbitalShellRoute(
      path: '/',
      initialBranchIndex: 0,
      eagerBranches: true,
      branches: [tripsModule, exploreModule, bookingsModule, profileModule],
      shellBuilder: tripsShellBuild,
      // Inherited by every branch (page → branch module → shell → modules
      // above → app): pushes inside a tab slide horizontally.
      pageFactory: tripsTabPageFactory,
    ),
  ],
);
