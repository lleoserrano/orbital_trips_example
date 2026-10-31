import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../modules/auth/auth_module.dart';
import '../../modules/lab/lab_module.dart';
import '../../modules/onboarding/onboarding_module.dart';
import '../../modules/trips/trips_shell_module.dart';
import '../bindings/app_bindings.dart';
import '../logging/app_logging.dart';
import '../logging/auditing_log_store.dart';
import '../logging/auditing_scope_factory.dart';
import '../widgets/not_found_view.dart';
import '../widgets/trips_page_factory.dart';

final class AppRouter {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static final auditingScopeFactory = AuditingScopeFactory(auditingLogStore);

  /// App id shown in the DevTools Orbital tab (matches [main] `enableOrbitalDevtools`).
  static const devtoolsAppId = 'Orbital Trips';

  static final _routingConfig = ValueNotifier<OrbitalRoutingConfig>(
    OrbitalRoutingConfig(
      modules: [onboardingModule, authModule, tripsShellModule, labModule],
      notFoundPageBuilder: (context) => const NotFoundView(),
      pageFactory: MaterialPage<void>.new,
    ),
  );

  /// Builds the trips app router (production defaults keep the DevTools bridge on).
  static OrbitalRouter buildTripsRouter({
    bool enableDevtoolsBridge = true,
    String devtoolsAppId = AppRouter.devtoolsAppId,
  }) {
    return OrbitalRouter.routingConfig(
      routingConfig: _routingConfig,
      bindings: appBindings,
      initialUri: resolveTripsInitialUri(),
      navigatorKey: navigatorKey,
      scopeFactory: auditingScopeFactory,
      logger: tripsLogger,
      enableDevtoolsBridge: enableDevtoolsBridge,
      devtoolsAppId: devtoolsAppId,
    );
  }

  /// Orbital router exposed to [MaterialApp.router].
  ///
  /// Host-level routes use [MaterialPage]; tab pushes inside the shell still
  /// inherit [tripsTabPageFactory] from [tripsShellModule].
  static final tripsRouter = buildTripsRouter();

  /// Resolves the cold-start URI (testable without building the router).
  static Uri resolveTripsInitialUri({String? platformRouteName}) {
    final platformRoute =
        platformRouteName ??
        WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    if (platformRoute.isEmpty || platformRoute == '/') {
      return Uri.parse('/onboarding');
    }
    return Uri.parse(platformRoute);
  }
}
