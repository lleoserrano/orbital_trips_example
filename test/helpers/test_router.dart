import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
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

/// Builds an isolated app around [modules], with the same root bindings
/// shape as `appBindings` but fresh instances, so tests never share the
/// global `AppRouter`.
Widget testApp({
  required List<OrbitalModule> modules,
  required String initialUri,
  RestClient? restClient,
  AuthSessionController? session,
}) {
  return MaterialApp.router(
    routerConfig: OrbitalRouter(
      pageFactory: tripsPageFactory,
      modules: modules,
      notFoundPageBuilder: (context) => const NotFoundView(),
      bindings: [
        OrbitalBinding.singleton<RestClient>((i) => restClient ?? RestClient()),
        OrbitalBinding.singleton<AuthSessionController>(
          (i) => session ?? AuthSessionController(),
        ),
        OrbitalBinding.singleton<AppShellController>(
          (i) => AppShellController(),
        ),
      ],
      initialUri: Uri.parse(initialUri),
      enableDevtoolsBridge: false,
    ),
  );
}

/// Pumps a few 100ms frames: enough for the router to resolve the initial
/// route and for its semantics to settle, while a 2s fake fetch is still
/// pending.
Future<void> pumpRouteSettled(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
