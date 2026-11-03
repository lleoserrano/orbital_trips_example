// ignore_for_file: experimental_member_use

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

import '../../../helpers/production_trips_router.dart';

Future<OrbitalRouter> _lab(WidgetTester tester, String path) =>
    pumpProductionTripsRouter(
      tester,
      initialUri: Uri.parse(path),
      includeLab: true,
    );

void main() {
  testWidgets('the Lab index lists and opens every demo', (tester) async {
    await _lab(tester, '/lab');
    await tester.scrollUntilVisible(find.text('Nested shell'), 200);
    await tester.tap(find.text('Nested shell'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nested OrbitalShellRoute'), findsOneWidget);
  });

  testWidgets('DI errors page runs each demo and shows its outcome', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 4000);
    addTearDown(tester.view.resetPhysicalSize);
    await _lab(tester, '/lab/di-errors');
    for (final (label, outcome) in const [
      ('Get before ready', 'OrbitalNotReadyException'),
      ('Cyclic graph', 'OrbitalDependencyCycleException'),
      ('Missing binding', 'OrbitalMissingDependencyException'),
      ('Disposed scope', 'OrbitalScopeDisposedException'),
      ('Slow dispose', 'finished before the callback'),
      ('Invalid routes', 'OrbitalDuplicateRouteException'),
      ('Module id collision', 'OrbitalModuleIdCollisionException'),
    ]) {
      final button = find.widgetWithText(OutlinedButton, label);
      await tester.runAsync(() async {
        await tester.tap(button);
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();
      expect(find.text(outcome), findsOneWidget);
    }
  });

  testWidgets('R13 router state shows the route and hides query values', (
    tester,
  ) async {
    final router = await _lab(tester, '/lab/router-state?token=hidden');
    expect(find.text('Router state'), findsOneWidget);
    expect(find.textContaining('hidden'), findsNothing);
    expect(find.text('Current: /lab/router-state?<redacted>'), findsOneWidget);
    expect(find.text('Last error: none'), findsOneWidget);
    expect(productionDelegate(router).lastError, isNull);
  });

  testWidgets('R21 Simulate loop stops at maxRedirects with an error toast', (
    tester,
  ) async {
    final router = await _lab(tester, '/lab/redirect-loop');
    await tester.tap(find.text('Simulate loop'));
    await tester.pumpAndSettle();

    final error = productionDelegate(router).lastError;
    expect(error, isA<OrbitalRedirectLoopException>());
    expect((error! as OrbitalRedirectLoopException).maxRedirects, 4);
    expect(find.text('Redirect loop stopped'), findsOneWidget);
    expect(productionDelegate(router).debugSnapshot().lastError, isNotNull);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('R40 outside the shell Swap config applies the new route', (
    tester,
  ) async {
    await _lab(tester, '/lab/routing-config');
    await tester.tap(find.text('Swap config'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Refused'), findsNothing);

    await tester.tap(find.text('Open swapped route'));
    await tester.pumpAndSettle();
    expect(find.text('Config swapped'), findsOneWidget);
  });

  testWidgets('R40 with the shell mounted Swap config is refused and logged', (
    tester,
  ) async {
    final router = await _lab(tester, '/app');
    await productionDelegate(router).pushNamed('/lab/routing-config');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Swap config'));
    await tester.pumpAndSettle();
    expect(find.text('Refused: routing_config_update_failure'), findsOneWidget);
    expect(AppRouter.maxRedirects, 4);
  });

  testWidgets('C21 the log console adds and removes its adapter', (
    tester,
  ) async {
    final before = tripsLogger.adapters.length;
    await _lab(tester, '/lab/log-console');

    await tester.tap(find.text('Add adapter'));
    await tester.pump();
    expect(tripsLogger.adapters.length, before + 1);
    tripsLogger.logError('lab_probe', 'seen');
    await tester.pump();
    expect(find.text('lab_probe: seen'), findsOneWidget);

    await tester.tap(find.text('Remove adapter'));
    await tester.pump();
    expect(tripsLogger.adapters.length, before);
    tripsLogger.logError('lab_probe', 'unseen');
    await tester.pump();
    expect(find.text('lab_probe: unseen'), findsNothing);
  });

  testWidgets('C21 the legacy writer delivers events and is undone on leave', (
    tester,
  ) async {
    final config = tripsLogger.config;
    final router = await _lab(tester, '/lab/log-console');

    await tester.tap(find.text('Use legacy writer'));
    await tester.pump();
    tripsLogger.logError('lab_probe', 'legacy');
    await tester.pump();
    expect(find.text('lab_probe: legacy'), findsOneWidget);
    expect(tripsLogger.config.colored, isFalse);

    await tester.tap(find.text('Navigate to log an event'));
    await tester.pumpAndSettle();
    expect(find.text('Router state'), findsOneWidget);
    await productionDelegate(router).pushNamedAndRemoveAll('/lab');
    await tester.pumpAndSettle();
    expect(tripsLogger.config, config);
  });

  testWidgets('snapshot page acquires and disposes a bridge handle', (
    tester,
  ) async {
    await _lab(tester, '/lab/snapshot');
    expect(find.text('Bridge enabled: false'), findsOneWidget);
    expect(find.text('Errors: n/a'), findsOneWidget);
    expect(find.text('Issues: n/a'), findsOneWidget);

    await tester.tap(find.text('Acquire handle'));
    await tester.pump();
    expect(find.text('Bridge enabled: true'), findsOneWidget);
    expect(find.text('Errors: 0'), findsOneWidget);

    await tester.tap(find.text('Dispose handle'));
    await tester.pump();
    expect(OrbitalDebugBridge.isEnabled, isFalse);
  });

  testWidgets('the snapshot page releases its handle when it leaves', (
    tester,
  ) async {
    final router = await _lab(tester, '/lab/snapshot');
    await tester.tap(find.text('Acquire handle'));
    await tester.pump();
    expect(OrbitalDebugBridge.isEnabled, isTrue);
    await productionDelegate(router).pushNamedAndRemoveAll('/lab');
    await tester.pumpAndSettle();
    expect(OrbitalDebugBridge.isEnabled, isFalse);
  });

  testWidgets('B01 and R25 the bundle mini-router blocks pop while loading', (
    tester,
  ) async {
    final router = await _lab(tester, '/lab/mini-router');
    expect(find.text('Open raw loading'), findsOneWidget);
    expect(productionDelegate(router).currentUri.path, '/lab/mini-router');

    await tester.tap(find.text('Open raw loading'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Raw loading finished'), findsNothing);
    final popScopes = tester.widgetList<PopScope<Object?>>(
      find.byWidgetPredicate((w) => w is PopScope && !w.canPop),
    );
    expect(popScopes, isNotEmpty);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Raw loading finished'), findsOneWidget);
  });

  testWidgets('R51 a nested shell throws a FlutterError', (tester) async {
    OrbitalShellRoute shell(String path, List<OrbitalModule> branches) =>
        OrbitalShellRoute(
          path: path,
          shellBuilder: (c, s) => OrbitalShellBranchStack(controller: s),
          branches: branches,
        );
    final router = OrbitalRouter(
      pageFactory: ({required key, required child}) =>
          MaterialPage<void>(key: key, child: child),
      enableDevtoolsBridge: false,
      initialUri: Uri.parse('/outer'),
      modules: [
        OrbitalModule(
          path: '/',
          routes: [
            shell('/outer', [
              OrbitalModule(
                path: '/a',
                routes: [
                  shell('/', [
                    OrbitalModule(
                      path: '/b',
                      routes: [
                        OrbitalPageRoute(
                          path: '/',
                          builder: (c, r) => const SizedBox(),
                        ),
                      ],
                    ),
                  ]),
                ],
              ),
            ]),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    expect('$error', contains('Nested OrbitalShellRoute is not supported'));
  });
}
