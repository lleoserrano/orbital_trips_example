import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/shell/shell_peer_controllers.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/config/app_config.dart';
import 'package:orbital_trips_example/src/application/config/app_config_repository.dart';
import 'package:orbital_trips_example/src/application/config/app_config_repository_impl.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_back_button_dispatcher.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_overlay.dart';
import 'package:orbital_trips_example/src/application/widgets/not_found_view.dart';
import 'package:orbital_trips_example/src/application/widgets/startup_error_view.dart';
import 'package:orbital_trips_example/src/application/widgets/trips_page_factory.dart';
import 'package:orbital_trips_example/src/application/navigation/app_exit_coordinator.dart';
import 'package:orbital_trips_example/src/application/navigation/root_navigation.dart';
import 'package:orbital_trips_example/src/application/toast/trips_toast_host.dart';
import 'package:orbital_trips_example/src/application/toast/trips_toast_controller.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_startup_options.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/controller/trip_detail_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/trip_detail_page.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/itinerary_day_page.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/controller/membership_controller.dart';

final _testScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// A [RestClient] whose first [failures] requests throw, then succeed
/// instantly. Lets page tests drive the error → retry → success path.
class FlakyRestClient extends RestClient {
  FlakyRestClient({this.failures = 0});

  int failures;
  int calls = 0;

  @override
  Future<void> fakeRequest(String url) async {
    calls++;
    if (failures > 0) {
      failures--;
      throw StateError('offline');
    }
  }
}

/// An [AppConfigRepository] that answers [config] instantly.
class FakeAppConfigRepository implements AppConfigRepository {
  FakeAppConfigRepository(this.config);

  final AppConfig config;

  @override
  Future<AppConfig> fetch() async => config;
}

/// Builds an isolated app around [modules], with the same root bindings
/// shape as `appBindings` but fresh instances, so tests never share the
/// global `AppRouter`.
///
/// Pass [logger] to observe the router's events (middleware order, scope
/// lifecycle); it defaults to a silent logger.
///
/// Pages see the test view's real [MediaQueryData] (size from
/// `tester.view.physicalSize` / `devicePixelRatio`, text scale from
/// `tester.platformDispatcher.textScaleFactorTestValue`); only
/// [disableAnimations] is overridden on top of it.
Widget testApp({
  required List<OrbitalModule> modules,
  required String initialUri,
  RestClient? restClient,
  AuthSessionController? session,
  AppShellController? shellController,
  AppConfigRepository? appConfigRepository,
  OrbitalLogger? logger,
  bool disableAnimations = true,
  OrbitalScopeFactory? scopeFactory,
  bool mountProductionUiBlocker = false,
  MembershipController? membership,
  SplashStartupOptions? startupOptions,
  Future<bool> Function()? onPopRoute,
  bool Function()? canHandlePopRoute,
  AppExitCallback? onExit,
  RootNavigator? rootNavigator,
}) {
  final client = restClient ?? RestClient();
  // Built once, outside the Builder: a view change (size, text scale) must
  // rebuild the MediaQuery, never recreate the router.
  // Fresh key per harness so tests do not share [AppRouter.navigatorKey] with
  // `app.main()` or each other, while still giving middleware a UI context.
  final testNavigatorKey = GlobalKey<NavigatorState>();
  final exitCoordinator = AppExitCoordinator(
    navigatorKey: testNavigatorKey,
    onExit: onExit,
  );
  late final OrbitalRouter testRouter;
  testRouter = OrbitalRouter(
    pageFactory: tripsPageFactory,
    modules: modules,
    notFoundPageBuilder: (context) => const NotFoundView(),
    errorPageBuilder: (context, error) => StartupErrorView(error: error),
    bindings: [
      OrbitalBinding.singleton<RestClient>((i) => client),
      OrbitalBinding.singleton<AuthSessionController>(
        (i) => session ?? AuthSessionController(),
      ),
      OrbitalBinding.singleton<AppShellController>(
        (i) => shellController ?? AppShellController(),
      ),
      OrbitalBinding.singleton<ShellPeerControllers>(
        (i) => ShellPeerControllers(),
      ),
      OrbitalBinding.singleton<SplashStartupOptions>(
        (i) => startupOptions ?? SplashStartupOptions(),
      ),
      OrbitalBinding.lazySingleton<AppConfigRepository>(
        (i) =>
            appConfigRepository ??
            AppConfigRepositoryImpl(
              restClient: i.get<RestClient>(),
              startupOptions: i.get<SplashStartupOptions>(),
            ),
      ),
      OrbitalBinding.singleton<MembershipController>(
        (i) => membership ?? MembershipController(),
      ),
      OrbitalBinding.singleton<RootNavigator>(
        (i) =>
            rootNavigator ??
            ((path) => testRouter.routerDelegate.pushNamedAndRemoveAll(path)),
      ),
    ],
    initialUri: Uri.parse(initialUri),
    navigatorKey: testNavigatorKey,
    retentionPolicy: AppRouter.retentionPolicy,
    scopeFactory: scopeFactory ?? AppRouter.tripsOrbitalScopeFactory,
    logger:
        logger ??
        OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    enableDevtoolsBridge: false,
    backButtonDispatcher: uiBlockerBackButtonDispatcher,
    onPopRoute: onPopRoute ?? exitCoordinator.handleRootPop,
    canHandlePopRoute: canHandlePopRoute ?? exitCoordinator.canHandleRootPop,
  );
  final app = MaterialApp.router(
    scaffoldMessengerKey: _testScaffoldMessengerKey,
    routerConfig: testRouter,
    builder: (context, child) => Stack(
      children: [
        if (mountProductionUiBlocker)
          Stack(
            children: [
              child!,
              UiBlockerOverlay(controller: uiBlocker),
            ],
          )
        else
          Scaffold(body: child),
        TripsToastOverlay(controller: tripsToastController),
      ],
    ),
  );
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(disableAnimations: disableAnimations),
      child: app,
    ),
  );
}

/// Pumps the signed-in shell on `/trips` with instant fixture latency.
Future<void> pumpSignedInTripsShell(
  WidgetTester tester, {
  RestClient? restClient,
  AuthSessionController? session,
  AppShellController? shellController,
  bool disableAnimations = true,
  OrbitalScopeFactory? scopeFactory,
}) async {
  await tester.binding.setSurfaceSize(const Size(1280, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    testApp(
      modules: [authModule, tripsShellModule],
      initialUri: '/trips',
      session: session ?? (AuthSessionController()..login()),
      restClient: restClient ?? FlakyRestClient(),
      shellController: shellController,
      disableAnimations: disableAnimations,
      scopeFactory: scopeFactory,
    ),
  );
  await pumpRouteSettled(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
}

/// Opens trip detail via deep link (avoids off-stage transition layout in tests).
Future<void> pumpSignedInTripDetail(
  WidgetTester tester, {
  String tripId = 'qxx-qxm-2027',
  RestClient? restClient,
}) async {
  await tester.binding.setSurfaceSize(const Size(1280, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    testApp(
      modules: [authModule, tripsShellModule],
      initialUri: '/trips/$tripId',
      session: AuthSessionController()..login(),
      restClient: restClient ?? FlakyRestClient(),
    ),
  );
  await pumpRouteSettled(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
  expect(find.text('Visits: 1'), findsOneWidget);
}

Finder _scrollableFor(Finder target) {
  final match = find.ancestor(of: target, matching: find.byType(Scrollable));
  return match.evaluate().isEmpty ? find.byType(Scrollable).first : match.first;
}

/// Opens a trip from the list (after [pumpSignedInTripsShell]).
Future<void> openTripFromList(WidgetTester tester, String title) async {
  expect(find.text('Your trips'), findsOneWidget);
  final finder = find.text(title);
  await tester.scrollUntilVisible(
    finder,
    500,
    scrollable: _scrollableFor(finder),
  );
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(find.text('Visits: 1'), findsOneWidget);
}

Finder _tripDetailBackButton(WidgetTester tester) {
  return find.descendant(
    of: find.byType(TripDetailPage),
    matching: find.byType(BackButton),
  );
}

/// Pops trip detail the way users do: AppBar back on the branch stack.
Future<void> popTripDetailFromAppBar(WidgetTester tester) async {
  await tester.tap(_tripDetailBackButton(tester));
  await tester.pumpAndSettle();
}

/// Starts an AppBar back pop without waiting for the exit transition.
Future<void> startPopTripDetailFromAppBar(WidgetTester tester) async {
  await tester.tap(_tripDetailBackButton(tester));
  await tester.pump();
}

/// [TripDetailController] for the visible detail route (branch stack).
TripDetailController visibleTripDetailController(WidgetTester tester) {
  final context = tester.element(find.byType(TripDetailPage));
  return context.getOrbital<TripDetailController>();
}

/// Invokes the itinerary day page Explore control (branch switch to Explore).
Future<void> tapItineraryDayExplore(WidgetTester tester) async {
  final exploreOnDay = find.descendant(
    of: find.byType(ItineraryDayPage),
    matching: find.widgetWithText(OutlinedButton, 'Explore'),
  );
  final button = tester.widget<OutlinedButton>(exploreOnDay);
  expect(button.onPressed, isNotNull);
  button.onPressed!();
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    500,
    scrollable: _scrollableFor(finder),
  );
  await tester.tap(finder);
  await tester.pump();
}

/// The [OrbitalRouterDelegate] of the app pumped by [testApp].
OrbitalRouterDelegate testDelegate(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  return (app.routerConfig! as OrbitalRouter).routerDelegate;
}

/// Runs a router call to completion. Guarded navigations only finish once a
/// frame is pumped, so awaiting the call before pumping would deadlock.
Future<void> navigateAndSettle(
  WidgetTester tester,
  Future<void> Function() navigate,
) async {
  final navigation = navigate();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  await navigation;
  await tester.pumpAndSettle();
}

/// Leaves the boarding route, so its QR timer is cancelled before teardown,
/// and disposes the router of [testApp].
Future<void> leaveTicketRoute(WidgetTester tester) async {
  final router =
      tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig!
          as OrbitalRouter;
  await navigateAndSettle(
    tester,
    () => router.routerDelegate.pushUriAndRemoveAll(Uri.parse('/trips')),
  );
  router.dispose();
  await tester.pump();
}

/// Retention keys for trip detail page scopes on the Trips branch (index 0).
Set<String> retainedTripsPageScopeKeys(AppShellController shellController) {
  final shell = shellController.currentShell;
  if (shell == null) {
    return {};
  }
  // Branch retention lives on OrbitalShellController.branchEngines, not the host
  // delegate from [testDelegate].
  final dynamic controller = shell;
  final dynamic engine = controller.branchEngines[0];
  if (engine == null) {
    return {};
  }
  final dynamic snapshot = engine.debugSnapshot();
  final scopes = snapshot.retainedPageScopes as List;
  return {for (final scope in scopes) scope.scopeKey as String};
}

/// Clears animation performance mode after tests that enable transitions.
Future<void> restoreTestAnimationMode(WidgetTester tester) async {
  await tester.pumpWidget(
    const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: SizedBox.shrink(),
    ),
  );
  await tester.pump();
}

/// Pumps a few 100ms frames: enough for the router to resolve the initial
/// route and for its semantics to settle, while a 2s fake fetch is still
/// pending.
Future<void> pumpRouteSettled(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
