import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/config/app_config.dart';
import 'package:orbital_trips_example/src/application/config/app_config_repository.dart';
import 'package:orbital_trips_example/src/application/config/app_config_repository_impl.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/application/widgets/not_found_view.dart';
import 'package:orbital_trips_example/src/application/widgets/trips_page_factory.dart';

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
Widget testApp({
  required List<OrbitalModule> modules,
  required String initialUri,
  RestClient? restClient,
  AuthSessionController? session,
  AppShellController? shellController,
  AppConfigRepository? appConfigRepository,
  OrbitalLogger? logger,
}) {
  final client = restClient ?? RestClient();
  return MaterialApp.router(
    routerConfig: OrbitalRouter(
      pageFactory: tripsPageFactory,
      modules: modules,
      notFoundPageBuilder: (context) => const NotFoundView(),
      bindings: [
        OrbitalBinding.singleton<RestClient>((i) => client),
        OrbitalBinding.singleton<AuthSessionController>(
          (i) => session ?? AuthSessionController(),
        ),
        OrbitalBinding.singleton<AppShellController>(
          (i) => shellController ?? AppShellController(),
        ),
        OrbitalBinding.lazySingleton<AppConfigRepository>(
          (i) =>
              appConfigRepository ??
              AppConfigRepositoryImpl(restClient: i.get<RestClient>()),
        ),
      ],
      initialUri: Uri.parse(initialUri),
      logger:
          logger ??
          OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
      enableDevtoolsBridge: false,
    ),
  );
}

/// The [OrbitalRouterDelegate] of the app pumped by [testApp].
OrbitalRouterDelegate testDelegate(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  return (app.routerConfig! as OrbitalRouter).routerDelegate;
}

/// Pumps a few 100ms frames: enough for the router to resolve the initial
/// route and for its semantics to settle, while a 2s fake fetch is still
/// pending.
Future<void> pumpRouteSettled(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
