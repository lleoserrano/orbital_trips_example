import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/widgets/global_async_loading_surface.dart';

void main() {
  test('buildTripsRouter wires retention policy and global async builder', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final router = AppRouter.buildTripsRouter(enableDevtoolsBridge: false);
    addTearDown(router.dispose);

    expect(router.routerDelegate.engine.retentionPolicy.maxModuleScopes, 64);
    expect(router.routerDelegate.engine.retentionPolicy.maxPageScopes, 64);
    expect(router.routingConfig.asyncNavigationBuilder, isNotNull);
    expect(
      router.routingConfig.asyncNavigationBuilder,
      same(AppRouter.globalAsyncNavigationBuilder),
    );
  });

  testWidgets('async route without its own builder shows the global surface', (
    tester,
  ) async {
    final router = OrbitalRouter(
      pageFactory: MaterialPage<void>.new,
      modules: [
        OrbitalModule(
          path: '/',
          routes: [
            OrbitalPageRoute(
              path: '/delayed',
              bindings: [
                OrbitalBinding.singletonAsync<String>((resolver) async {
                  await Future<void>.delayed(const Duration(milliseconds: 80));
                  return 'ready';
                }),
              ],
              builder: (context, routeContext) =>
                  Text(context.getOrbital<String>()),
            ),
          ],
        ),
      ],
      scopeFactory: AppRouter.tripsOrbitalScopeFactory,
      initialUri: Uri.parse('/delayed'),
      asyncNavigationBuilder: AppRouter.globalAsyncNavigationBuilder,
      enableDevtoolsBridge: false,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(find.byType(GlobalAsyncLoadingSurface), findsOneWidget);
    expect(find.text('Orbital Trips'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('ready'), findsOneWidget);
  });

  // Pins CURRENT behaviour of orbital_router_delegate.dart (buildPagesFor) at
  // febe6f8: while the root scope initializes, the stack is empty and no
  // navigation is active yet, so the not-found page is what renders. This is
  // why AppConfig is bound on the splash route, whose async navigation shows
  // a loading view, instead of in appBindings.
  testWidgets('a root singletonAsync binding shows not-found until it '
      'resolves, not the async loading surface (Orbital 0.6.0 limitation)', (
    tester,
  ) async {
    final router = OrbitalRouter(
      pageFactory: MaterialPage<void>.new,
      bindings: [
        OrbitalBinding.singletonAsync<String>((resolver) async {
          await Future<void>.delayed(const Duration(seconds: 1));
          return 'config';
        }),
      ],
      modules: [
        OrbitalModule(
          path: '/start',
          routes: [
            OrbitalPageRoute(
              path: '/',
              builder: (context, routeContext) =>
                  Text('start with ${context.getOrbital<String>()}'),
            ),
          ],
        ),
      ],
      notFoundPageBuilder: (context) => const Text('not found'),
      asyncNavigationBuilder: AppRouter.globalAsyncNavigationBuilder,
      initialUri: Uri.parse('/start'),
      enableDevtoolsBridge: false,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('not found'), findsOneWidget);
    expect(find.byType(GlobalAsyncLoadingSurface), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('start with config'), findsOneWidget);
    expect(find.text('not found'), findsNothing);
  });
}
