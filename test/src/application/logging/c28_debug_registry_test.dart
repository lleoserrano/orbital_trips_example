import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

OrbitalRouter? c28SuiteIsolationLeakRouter;

void main() {
  test(
    'C28 router engine auto-registers with OrbitalDebugRegistry until dispose',
    () {
      OrbitalDebugRegistry.instance.resetForTesting();
      addTearDown(OrbitalDebugRegistry.instance.resetForTesting);

      final router = OrbitalRouter(
        pageFactory: MaterialPage<void>.new,
        enableDevtoolsBridge: false,
        initialUri: Uri.parse('/'),
        modules: [
          OrbitalModule(
            path: '/',
            routes: [
              OrbitalPageRoute(
                path: '/',
                builder: (context, route) => const SizedBox(),
              ),
            ],
          ),
        ],
      );
      expect(OrbitalDebugRegistry.instance.currentRouter(), isNotNull);
      router.dispose();
      expect(OrbitalDebugRegistry.instance.currentRouter(), isNull);
    },
  );

  test(
    'C28 suite tearDown leaves registry empty after a prior test leaks a router',
    () {
      TestWidgetsFlutterBinding.ensureInitialized();
      c28SuiteIsolationLeakRouter = AppRouter.buildTripsRouter(
        enableDevtoolsBridge: false,
        initialUri: Uri.parse('/onboarding'),
      );
      expect(OrbitalDebugRegistry.instance.currentRouter(), isNotNull);
      expect(OrbitalDebugRegistry.instance.currentScopeTree(), isNotNull);
    },
  );

  test(
    'C28 suite tearDown clears leaked router and scope tree registrations',
    () {
      expect(OrbitalDebugRegistry.instance.currentRouter(), isNull);
      expect(OrbitalDebugRegistry.instance.currentScopeTree(), isNull);
      c28SuiteIsolationLeakRouter?.dispose();
      c28SuiteIsolationLeakRouter = null;
    },
  );

  testWidgets(
    'C28 disposing buildTripsRouter clears router debug registration',
    (tester) async {
      OrbitalDebugRegistry.instance.resetForTesting();
      addTearDown(OrbitalDebugRegistry.instance.resetForTesting);

      final router = AppRouter.buildTripsRouter(
        enableDevtoolsBridge: true,
        initialUri: Uri.parse('/onboarding'),
      );
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(OrbitalDebugRegistry.instance.currentRouter(), isNotNull);
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      expect(OrbitalDebugRegistry.instance.currentRouter(), isNull);
    },
  );
}
