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

  testWidgets(
    'routing config global builder builds GlobalAsyncLoadingSurface',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => AppRouter.globalAsyncNavigationBuilder(
              context,
              OrbitalAsyncNavigationState(
                uri: Uri.parse('/trips'),
                background: const SizedBox.shrink(),
                hasAsyncBindings: true,
                hasAsyncMiddlewares: false,
                blocksPop: false,
              ),
            ),
          ),
        ),
      );
      expect(find.byType(GlobalAsyncLoadingSurface), findsOneWidget);
    },
  );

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
}
