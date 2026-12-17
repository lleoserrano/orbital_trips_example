import 'dart:async';

import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../presentation/lab_mini_router_page.dart';

/// Outcome of one Lab demo: the type the demo caught, or what it observed.
@immutable
final class LabDemoResult {
  const LabDemoResult(this.title, this.outcome);

  final String title;
  final String outcome;
}

final class _Pending extends OrbitalLifecycle {
  _Pending(this._gate);

  final Future<void> _gate;

  @override
  Future<void> onInit() => _gate;
}

final class _CycleA {}

final class _CycleB {}

final class _Missing {}

final class _Held {}

final class _SlowResource {}

Future<LabDemoResult> _caught(
  String title,
  FutureOr<void> Function() demo,
) async {
  Object? caught;
  try {
    await demo();
  } on Object catch (error) {
    caught = error;
  }
  return LabDemoResult(
    title,
    caught == null ? 'no error' : '${caught.runtimeType}',
  );
}

/// `get` on an async binding that is still resolving.
Future<LabDemoResult> getBeforeReady() async {
  final container = OrbitalContainer.createRoot();
  final gate = Completer<void>();
  container.register(
    OrbitalBinding.lazySingletonAsync<_Pending>(
      (_) async => _Pending(gate.future),
    ),
  );
  final pending = container.getAsync<_Pending>();
  await Future<void>.delayed(Duration.zero);
  final result = await _caught(
    'Get before ready',
    () => container.get<_Pending>(),
  );
  gate.complete();
  await pending;
  await container.dispose();
  return result;
}

/// Two bindings that resolve each other.
Future<LabDemoResult> cyclicGraph() async {
  final container = OrbitalContainer.createRoot()
    ..register(
      OrbitalBinding.lazySingleton<_CycleA>(
        (r) => (r.get<_CycleB>(), _CycleA()).$2,
      ),
    )
    ..register(
      OrbitalBinding.lazySingleton<_CycleB>(
        (r) => (r.get<_CycleA>(), _CycleB()).$2,
      ),
    );
  final result = await _caught('Cyclic graph', () => container.get<_CycleA>());
  await container.dispose();
  return result;
}

/// A type nobody registered.
Future<LabDemoResult> missingBinding() async {
  final container = OrbitalContainer.createRoot();
  final result = await _caught(
    'Missing binding',
    () => container.get<_Missing>(),
  );
  await container.dispose();
  return result;
}

/// A resolver kept after its scope was disposed, like one held past the wizard.
Future<LabDemoResult> disposedScopeResolver() async {
  final container = OrbitalContainer.createRoot()
    ..register(OrbitalBinding.lazySingleton<_Held>((_) => _Held()));
  await container.dispose();
  return _caught('Disposed scope', () => container.get<_Held>());
}

/// A dispose callback slower than `disposeTimeout` does not hold the scope.
Future<LabDemoResult> slowDispose({
  Duration disposeTimeout = const Duration(milliseconds: 50),
  Duration callback = const Duration(milliseconds: 400),
}) async {
  final container = OrbitalContainer.createRoot(disposeTimeout: disposeTimeout)
    ..register(
      OrbitalBinding.lazySingleton<_SlowResource>(
        (_) => _SlowResource(),
        dispose: (_) => Future<void>.delayed(callback),
      ),
    );
  container.get<_SlowResource>();
  final watch = Stopwatch()..start();
  await container.dispose();
  return LabDemoResult(
    'Slow dispose',
    watch.elapsed < callback
        ? 'finished before the callback'
        : 'finished after the callback',
  );
}

/// The same path twice in one module fails while the tree is validated.
Future<LabDemoResult> invalidRoutes() => _caught(
  'Invalid routes',
  () => OrbitalRouter(
    pageFactory: labMiniPage,
    enableDevtoolsBridge: false,
    modules: [
      OrbitalModule(
        path: '/',
        routes: [
          OrbitalPageRoute(path: '/twice', builder: labMiniFinishedBuild),
          OrbitalPageRoute(path: '/twice', builder: labMiniFinishedBuild),
        ],
      ),
    ],
  ),
);

final class _FactoryLifecycleDemo extends OrbitalLifecycle {}

/// A factory binding whose instance implements [OrbitalLifecycle] (C03).
Future<LabDemoResult> factoryWithLifecycle() async {
  final container = OrbitalContainer.createRoot()
    ..register(OrbitalBinding.factory<Object>((_) => _FactoryLifecycleDemo()));
  final result = await _caught(
    'Factory with lifecycle',
    () => container.get<Object>(),
  );
  await container.dispose();
  return result;
}

/// One module id cannot name two points of the tree.
Future<LabDemoResult> moduleIdCollision() {
  OrbitalModule shared(String path) => OrbitalModule(
    id: 'shared',
    path: path,
    routes: [OrbitalPageRoute(path: '/', builder: labMiniFinishedBuild)],
  );
  return _caught(
    'Module id collision',
    () => OrbitalRouter(
      pageFactory: labMiniPage,
      enableDevtoolsBridge: false,
      modules: [
        OrbitalModule(
          path: '/',
          routes: [
            OrbitalModuleRoute(module: shared('/alpha')),
            OrbitalModuleRoute(module: shared('/beta')),
          ],
        ),
      ],
    ),
  );
}
