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
///
/// Every root factory appends to [created] when it runs. [RestClient] is
/// lazy and only the [BookingsRepository] factory reads it, so its entry
/// marks the moment the repository is created; it also records whether the
/// session was ready at that moment.
Future<OrbitalContainer> _bookingsScope(
  OrbitalEventLog log, {
  bool withAuthSession = true,
  bool lazySession = false,
  List<String>? created,
}) async {
  late final OrbitalContainer root;
  root = OrbitalContainer.createRoot(logger: log.logger)
    ..register(
      OrbitalBinding.lazySingleton<RestClient>((i) {
        created?.add(
          'BookingsRepository (session ready: '
          '${root.isReady<AuthSessionController>()})',
        );
        return RestClient();
      }),
    );
  if (withAuthSession) {
    AuthSessionController session(OrbitalResolver i) {
      created?.add('AuthSessionController');
      return AuthSessionController()..login();
    }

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
    test('initialize creates the session and makes it ready before it '
        'creates the repository, although the repository factory never '
        'reads it', () async {
      final created = <String>[];
      final scope = await _bookingsScope(
        OrbitalEventLog(),
        lazySession: true,
        created: created,
      );
      final root = scope.parent!;

      expect(created, isEmpty);
      expect(root.isReady<AuthSessionController>(), isFalse);
      await scope.initialize();

      // Only dependsOn creates the lazy session; without it the repository
      // is created first (or alone) and the order below breaks.
      expect(created, [
        'AuthSessionController',
        'BookingsRepository (session ready: true)',
      ]);
      // Both module bindings are eager: ready with no get.
      expect(scope.isReady<BookingsRepository>(), isTrue);
      expect(scope.isReady<BookingsUseCase>(), isTrue);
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
      (OrbitalLogEventName.injectorRegister, 'ShareDraft', 'factory'),
      (OrbitalLogEventName.asyncWait, owner, null),
      (OrbitalLogEventName.asyncReady, owner, null),
    ]);
  });
}
