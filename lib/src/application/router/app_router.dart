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
import '../widgets/global_async_loading_surface.dart';
import '../widgets/not_found_view.dart';
import '../widgets/trips_page_factory.dart';

final class AppRouter {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static final auditingScopeFactory = AuditingScopeFactory(auditingLogStore);

  /// Production scope factory wired into [buildTripsRouter] (3s dispose timeout).
  static OrbitalScopeFactory get tripsOrbitalScopeFactory =>
      auditingScopeFactory;

  /// App id shown in the DevTools Orbital tab (matches [configureOrbitalDevtools]).
  static const devtoolsAppId = 'Orbital Trips';

  static const retentionPolicy = OrbitalRetentionPolicy(
    maxModuleScopes: 64,
    maxPageScopes: 64,
  );

  static Widget globalAsyncNavigationBuilder(
    BuildContext context,
    OrbitalAsyncNavigationState state,
  ) => GlobalAsyncLoadingSurface(state: state);

  static final _routingConfig = ValueNotifier<OrbitalRoutingConfig>(
    OrbitalRoutingConfig(
      modules: [onboardingModule, authModule, tripsShellModule, labModule],
      notFoundPageBuilder: (context) => const NotFoundView(),
      pageFactory: tripsPageFactory,
      asyncNavigationBuilder: globalAsyncNavigationBuilder,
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
      scopeFactory: tripsOrbitalScopeFactory,
      retentionPolicy: retentionPolicy,
      logger: tripsLogger,
      enableDevtoolsBridge: enableDevtoolsBridge,
      devtoolsAppId: devtoolsAppId,
    );
  }

  /// Orbital router exposed to [MaterialApp.router].
  ///
  /// Host-level routes use [tripsPageFactory]; tab pushes inside the shell
  /// still inherit [tripsTabPageFactory] from [tripsShellModule].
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
