import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/lab/domain/lab_demos.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('C16 get before ready throws OrbitalNotReadyException', () async {
    expect((await getBeforeReady()).outcome, 'OrbitalNotReadyException');
  });

  test('C17 a cyclic graph throws OrbitalDependencyCycleException', () async {
    expect((await cyclicGraph()).outcome, 'OrbitalDependencyCycleException');
  });

  test('C22 a missing binding throws its exception', () async {
    expect(
      (await missingBinding()).outcome,
      'OrbitalMissingDependencyException',
    );
  });

  test('a resolver kept past its scope reports the disposed scope', () async {
    expect(
      (await disposedScopeResolver()).outcome,
      'OrbitalScopeDisposedException',
    );
  });

  test('a slow dispose is bounded by disposeTimeout', () async {
    expect((await slowDispose()).outcome, contains('before the callback'));
  });

  test('a slow dispose within budget waits for the callback', () async {
    final result = await slowDispose(
      disposeTimeout: const Duration(seconds: 2),
      callback: const Duration(milliseconds: 10),
    );
    expect(result.outcome, contains('after the callback'));
  });

  test('R05 invalid routes fail while the tree is validated', () async {
    expect((await invalidRoutes()).outcome, 'OrbitalDuplicateRouteException');
  });

  test('R10 one module id cannot name two points of the tree', () async {
    expect(
      (await moduleIdCollision()).outcome,
      'OrbitalModuleIdCollisionException',
    );
  });

  test('R42 the logger emits the documented event names', () {
    final names = <String>[];
    OrbitalLogger(
      writer: (event, formatted) => names.add(event.name),
    ).logError('lab_probe', 'probe');
    expect(names, ['lab_probe']);
    expect(OrbitalLogEventName.routeNavigation, 'route_navigation');
    expect(OrbitalLogEventName.dependencyCycle, 'dependency_cycle');
  });
}
