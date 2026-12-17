import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../modules/auth/auth_module.dart';
import '../../modules/booking/booking_module.dart';
import '../../modules/lab/lab_module.dart';
import '../../modules/premium/premium_module.dart';
import '../../modules/tickets/tickets_module.dart';
import '../../modules/onboarding/onboarding_module.dart';
import '../../modules/splash/splash_module.dart';
import '../../modules/trips/trips_shell_module.dart';
import '../bindings/app_bindings.dart';
import '../logging/app_logging.dart';
import '../logging/auditing_log_store.dart';
import '../logging/auditing_scope_factory.dart';
import '../navigation/app_exit_coordinator.dart';
import '../toast/trips_toast_controller.dart';
import '../ui/ui_blocker_back_button_dispatcher.dart';
import '../widgets/global_async_loading_surface.dart';
import '../widgets/not_found_view.dart';
import '../widgets/startup_error_view.dart';
import '../widgets/trips_page_factory.dart';

final class AppRouter {
  static final navigatorKey = GlobalKey<NavigatorState>();

  /// Scopes decorated with auditing: every createChild/register/dispose
  /// becomes an event on the audit trail (custom [OrbitalScopeFactory]).
  static final auditingScopeFactory = AuditingScopeFactory(auditingLogStore);

  /// Production scope factory wired into [buildTripsRouter] (3s dispose timeout).
  static OrbitalScopeFactory get tripsOrbitalScopeFactory =>
      auditingScopeFactory;

  /// Trip detail pages use persistent scopes; cap retained page scopes at 3
  /// (R35) while keeping module scopes generous for explore filters (R33).
  static const retentionPolicy = OrbitalRetentionPolicy(
    maxModuleScopes: 64,
    maxPageScopes: 3,
  );

  /// App id shown in the DevTools Orbital tab (matches [configureOrbitalDevtools]).
  static const devtoolsAppId = 'Orbital Trips';

  /// Global async navigation builder: the fallback loading surface for any
  /// async route that has no `asyncNavigationBuilder` of its own (wired at
  /// the [OrbitalRoutingConfig] level).
  static Widget globalAsyncNavigationBuilder(
    BuildContext context,
    OrbitalAsyncNavigationState state,
  ) => GlobalAsyncLoadingSurface(state: state);

  /// Redirect chains longer than this fail with a redirect loop error (R21).
  static const maxRedirects = 4;

  static OrbitalRoutingConfig _config({
    required bool includeLab,
    bool swapped = false,
  }) {
    return OrbitalRoutingConfig(
      maxRedirects: maxRedirects,
      modules: [
        splashModule,
        onboardingModule,
        authModule,
        tripsShellModule,
        bookingModule,
        ticketsModule,
        premiumModule,
        if (includeLab) labModule,
        if (swapped) labSwappedModule,
      ],
      notFoundPageBuilder: (context) => const NotFoundView(),
      errorPageBuilder: (context, error) => StartupErrorView(error: error),
      // Global page factory: branded transition on every route, a custom
      // OrbitalPageFactory at the routing config level.
      pageFactory: tripsPageFactory,
      asyncNavigationBuilder: globalAsyncNavigationBuilder,
    );
  }

  static ValueNotifier<OrbitalRoutingConfig>? _activeRoutingConfig;

  /// Publishes a config with one extra module to the most recently built
  /// router. The router applies it outside the shell; with the shell mounted
  /// it refuses and logs `routing_config_update_failure` (R40).
  static void swapRoutingConfig() {
    _activeRoutingConfig!.value = _config(includeLab: true, swapped: true);
  }

  /// Builds the trips app router (production defaults keep the DevTools bridge on).
  static OrbitalRouter buildTripsRouter({
    bool includeLab = kDebugMode,
    bool enableDevtoolsBridge = true,
    String devtoolsAppId = AppRouter.devtoolsAppId,
    Uri? initialUri,
    Future<bool> Function()? onPopRoute,
    bool Function()? canHandlePopRoute,
    AppExitCallback? onAppExit,
  }) {
    final exitCoordinator = onAppExit != null
        ? AppExitCoordinator(onExit: onAppExit)
        : appExitCoordinator;
    final rootPopHandler = onPopRoute ?? exitCoordinator.handleRootPop;
    final routingConfig = ValueNotifier(_config(includeLab: includeLab));
    _activeRoutingConfig = routingConfig;
    return OrbitalRouter.routingConfig(
      routingConfig: routingConfig,
      bindings: appBindings,
      initialUri: initialUri ?? resolveTripsInitialUri(),
      navigatorKey: navigatorKey,
      scopeFactory: tripsOrbitalScopeFactory,
      retentionPolicy: retentionPolicy,
      // Shared logger: the router emits every navigation and middleware
      // event to tripsLogger.
      logger: tripsLogger,
      enableDevtoolsBridge: enableDevtoolsBridge,
      devtoolsAppId: devtoolsAppId,
      backButtonDispatcher: uiBlockerBackButtonDispatcher,
      onPopRoute: rootPopHandler,
      // P-4: back at initialUri is claimed only while the exit dialog would
      // show (AppExitCoordinator.canHandleRootPop, `true` by default);
      // otherwise Android shows the predictive back-to-home preview.
      canHandlePopRoute: canHandlePopRoute ?? exitCoordinator.canHandleRootPop,
      onNavigationError: _showNavigationError,
    );
  }

  static void _showNavigationError(Object error) {
    tripsToastController.show(
      TripsToast(
        message: error is OrbitalRedirectLoopException
            ? 'Redirect loop stopped'
            : 'Navigation failed',
        kind: TripsToastKind.error,
      ),
    );
  }

  /// Orbital router exposed to [MaterialApp.router].
  ///
  /// Host-level routes use [tripsPageFactory]; tab pushes inside the shell
  /// still inherit [tripsTabPageFactory] from [tripsShellModule].
  static OrbitalRouter? _tripsRouter;

  static OrbitalRouter get tripsRouter => _tripsRouter ??= buildTripsRouter();

  /// Tears down the production router and its route scopes (host-level tickets
  /// included). Safe to call when no [MaterialApp.router] still references it.
  static void disposeTripsRouter() {
    _tripsRouter?.dispose();
    _tripsRouter = null;
  }

  /// Resolves the cold-start URI (testable without building the router).
  ///
  /// Defaults cold starts to `/splash`, but only when the platform hasn't
  /// handed the app a real deep link (e.g. `/bookings`). Passing a hardcoded
  /// `/splash` unconditionally would silently discard any cold-start deep
  /// link.
  static Uri resolveTripsInitialUri({String? platformRouteName}) {
    final platformRoute =
        platformRouteName ??
        WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    if (platformRoute.isEmpty || platformRoute == '/') {
      return Uri.parse('/splash');
    }
    final uri = Uri.parse(platformRoute);
    if (uri.scheme == 'orbitaltrips') {
      return Uri(
        path: uri.path.isEmpty ? '/' : uri.path,
        queryParameters: uri.queryParameters.isEmpty
            ? null
            : Map<String, String>.from(uri.queryParameters),
      );
    }
    return uri;
  }
}
