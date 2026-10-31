import 'package:orbital/orbital.dart';

import 'auditing_log_store.dart';

/// Custom [OrbitalScopeFactory] that delegates to an inner factory and records
/// every `createChild`, `register`, and `dispose` on [AuditingLogStore].
final class AuditingScopeFactory implements OrbitalScopeFactory {
  const AuditingScopeFactory(
    this.store, {
    this.inner = const DefaultOrbitalScopeFactory(
      disposeTimeout: Duration(seconds: 3),
    ),
  });

  final AuditingLogStore store;
  final DefaultOrbitalScopeFactory inner;

  @override
  OrbitalScope createRoot({required OrbitalLogger logger}) {
    final root = inner.createRoot(logger: logger);
    return _AuditingScope(root, store, isRoot: true);
  }
}

/// Returns the inner [OrbitalContainer] for scopes created by [AuditingScopeFactory].
OrbitalContainer innerOrbitalContainer(OrbitalScope scope) =>
    (scope as _AuditingScope)._inner as OrbitalContainer;

final class _AuditingScope implements OrbitalScope {
  _AuditingScope(this._inner, this._store, {this.isRoot = false});

  final OrbitalScope _inner;
  final AuditingLogStore _store;
  final bool isRoot;

  @override
  String get name => _inner.name;

  @override
  OrbitalScope? get parent => _inner.parent;

  @override
  bool get persistent => _inner.persistent;

  @override
  bool get isDisposed => _inner.isDisposed;

  @override
  Iterable<OrbitalBinding> get bindings => _inner.bindings;

  @override
  OrbitalScope createChild({required String name, bool persistent = false}) {
    final child = _inner.createChild(name: name, persistent: persistent);
    _store.log(
      'scope',
      'scope $name created under ${_inner.name}',
      name: 'scope_created',
    );
    return _AuditingScope(child, _store);
  }

  @override
  void register(OrbitalBinding binding) {
    _store.log(
      'injector',
      'binding ${binding.valueType}'
          '${binding.key == null ? '' : ' #${binding.key!.value}'} '
          'registered as ${binding.type.name}',
      name: 'binding_registered',
      details: {
        'type': binding.valueType.toString(),
        'key': binding.key?.value,
      },
    );
    _inner.register(binding);
  }

  @override
  Future<void> initialize() => _inner.initialize();

  @override
  Future<void> dispose() async {
    await _inner.dispose();
    if (!isRoot) {
      _store.log(
        'scope',
        'scope ${_inner.name} disposed',
        name: 'scope_disposed',
      );
    }
  }

  @override
  T get<T extends Object>({OrbitalKey? key}) => _inner.get<T>(key: key);

  @override
  Future<T> getAsync<T extends Object>({OrbitalKey? key}) =>
      _inner.getAsync<T>(key: key);

  @override
  T? getOrNull<T extends Object>({OrbitalKey? key}) =>
      _inner.getOrNull<T>(key: key);

  @override
  bool isRegistered<T extends Object>({OrbitalKey? key}) =>
      _inner.isRegistered<T>(key: key);

  @override
  bool isReady<T extends Object>({OrbitalKey? key}) =>
      _inner.isReady<T>(key: key);
}
