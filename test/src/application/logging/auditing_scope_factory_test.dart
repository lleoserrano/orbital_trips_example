import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/auditing_log_store.dart';
import 'package:orbital_trips_example/src/application/logging/auditing_scope_factory.dart';

void main() {
  test('auditing scope reports inner scope disposal', () async {
    final root = AuditingScopeFactory(
      AuditingLogStore(),
    ).createRoot(logger: OrbitalLogger());
    final child = root.createChild(name: 'route:/x');

    expect(child.isDisposed, isFalse);
    await child.dispose();
    expect(child.isDisposed, isTrue);
    expect(root.isDisposed, isFalse);

    await root.dispose();
    expect(root.isDisposed, isTrue);
  });

  test(
    'createRoot returns a scope that audits createChild, register and dispose',
    () async {
      final store = AuditingLogStore();
      final factory = AuditingScopeFactory(store);
      final root = factory.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );

      final child = root.createChild(name: 'module:test');
      child.register(OrbitalBinding.singleton<int>((i) => 42));
      await child.dispose();

      final categories = store.entries.map((e) => e.category).toSet();
      expect(categories, contains('scope'));
      expect(categories, contains('injector'));
      expect(store.entries.any((e) => e.name == 'scope_created'), isTrue);
      expect(store.entries.any((e) => e.name == 'scope_disposed'), isTrue);
      expect(store.entries.any((e) => e.name == 'binding_registered'), isTrue);
    },
  );

  test('decorated scope delegates get and register', () {
    final store = AuditingLogStore();
    final factory = AuditingScopeFactory(store);
    final root = factory.createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );

    root.register(OrbitalBinding.singleton<int>((i) => 42));
    expect(root.get<int>(), 42);
    expect(root.isRegistered<int>(), isTrue);
    expect(root.isReady<int>(), isTrue);
  });

  test('decorated scope forwards resolver helpers and metadata', () async {
    final store = AuditingLogStore();
    final factory = AuditingScopeFactory(store);
    final root = factory.createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );

    expect(root.name, 'root');
    expect(root.parent, isNull);
    expect(root.persistent, isFalse);
    expect(root.bindings, isEmpty);

    root.register(
      OrbitalBinding.lazySingletonAsync<String>((i) async => 'ready'),
    );
    await root.initialize();
    expect(await root.getAsync<String>(), 'ready');
    expect(root.getOrNull<String>(), 'ready');

    final child = root.createChild(name: 'child', persistent: true);
    expect(child.parent, same(root));
    expect(child.persistent, isTrue);
    await child.dispose();
  });

  group('innerOrbitalContainer', () {
    test('unwraps the container of root and child auditing scopes', () async {
      final root = AuditingScopeFactory(AuditingLogStore()).createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      addTearDown(root.dispose);
      final child = root.createChild(name: 'child');

      final rootContainer = innerOrbitalContainer(root);
      final childContainer = innerOrbitalContainer(child);

      expect(rootContainer.name, 'root');
      expect(childContainer.name, 'child');
      expect(childContainer.disposeTimeout, const Duration(seconds: 3));
    });

    test('throws ArgumentError for scopes from another factory', () async {
      final plain = const DefaultOrbitalScopeFactory().createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      addTearDown(plain.dispose);

      expect(
        () => innerOrbitalContainer(plain),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message,
            'message',
            contains('AuditingScopeFactory'),
          ),
        ),
      );
    });
  });
}
