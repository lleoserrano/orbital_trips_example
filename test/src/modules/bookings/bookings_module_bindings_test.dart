import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/bookings/bookings_module.dart';
import 'package:orbital_trips_example/src/modules/bookings/domain/repositories/bookings_repository.dart';
import 'package:orbital_trips_example/src/modules/bookings/domain/usecases/bookings_usecase.dart';

import '../../../helpers/orbital_event_log.dart';

/// Builds the scope tree the router builds at runtime: a root with what
/// `appBindings` provides, and a child with the [bookingsModule] bindings.
/// The module scope is returned uninitialized.
///
/// [lazySession] registers the root [AuthSessionController] lazily, so only
/// an explicit `get` or a `dependsOn` prerequisite creates it.
Future<OrbitalContainer> _bookingsScope(
  OrbitalEventLog log, {
  bool withAuthSession = true,
  bool lazySession = false,
}) async {
  final root = OrbitalContainer.createRoot(logger: log.logger)
    ..register(OrbitalBinding.singleton<RestClient>((i) => RestClient()));
  if (withAuthSession) {
    AuthSessionController session(OrbitalResolver i) =>
        AuthSessionController()..login();
    root.register(
      lazySession
          ? OrbitalBinding.lazySingleton<AuthSessionController>(session)
          : OrbitalBinding.singleton<AuthSessionController>(session),
    );
  }
  await root.initialize();
  addTearDown(root.dispose);

  final module = root.createChild(name: 'module:/bookings');
  for (final binding in bookingsModule.bindings) {
    module.register(binding);
  }
  return module;
}

void main() {
  group('BookingsRepository dependsOn AuthSessionController', () {
    test('initialize readies the session before creating the repository, '
        'although the repository factory never reads it', () async {
      final scope = await _bookingsScope(OrbitalEventLog(), lazySession: true);
      final root = scope.parent!;

      expect(root.isReady<AuthSessionController>(), isFalse);
      await scope.initialize();

      expect(root.isReady<AuthSessionController>(), isTrue);
      expect(scope.isReady<BookingsRepository>(), isTrue);
    });

    test(
      'initialize fails when the root has no AuthSessionController',
      () async {
        final scope = await _bookingsScope(
          OrbitalEventLog(),
          withAuthSession: false,
        );

        await expectLater(
          scope.initialize(),
          throwsA(isA<OrbitalMissingDependencyException>()),
        );
      },
    );
  });

  group('ordered eager init', () {
    test('initialize creates both eagerly, the repository first even though '
        'the use case is declared first', () async {
      final log = OrbitalEventLog();
      final scope = await _bookingsScope(log);

      expect(scope.isReady<BookingsRepository>(), isFalse);
      await scope.initialize();

      // Ready without any get: the bindings are eager singletons.
      expect(scope.isReady<BookingsRepository>(), isTrue);
      expect(scope.isReady<BookingsUseCase>(), isTrue);

      // A scope disposes in reverse creation order, so the teardown reveals
      // the order initialize created them in.
      await scope.dispose();
      expect(
        [
          for (final event in log.named(OrbitalLogEventName.injectorDispose))
            if ('${event.details['type']}'.startsWith('Bookings'))
              event.details['type'],
        ],
        ['BookingsUseCase', 'BookingsRepository'],
      );
    });
  });

  test('every binding is registered, as declared, before the module scope '
      'reports ready (register → wait → ready)', () async {
    final log = OrbitalEventLog();
    final scope = await _bookingsScope(log);
    await scope.initialize();

    const owner = 'module:/bookings';
    final trail = [
      for (final event in log.events)
        if (event.name == OrbitalLogEventName.injectorRegister &&
            event.details['scopeName'] == owner)
          (event.name, event.details['type'], event.details['bindingType'])
        else if ((event.name == OrbitalLogEventName.asyncWait ||
                event.name == OrbitalLogEventName.asyncReady) &&
            event.details['owner'] == owner)
          (event.name, owner, null),
    ];
    expect(trail, [
      (OrbitalLogEventName.injectorRegister, 'BookingsUseCase', 'singleton'),
      (OrbitalLogEventName.injectorRegister, 'BookingsRepository', 'singleton'),
      (OrbitalLogEventName.asyncWait, owner, null),
      (OrbitalLogEventName.asyncReady, owner, null),
    ]);
  });
}
