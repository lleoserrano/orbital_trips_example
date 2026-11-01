import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/services/flight_watcher.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/follow_flight_button.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/orbital_scope_harness.dart';

void main() {
  testWidgets('C13 FollowFlightButton registers FlightWatcher on first tap', (
    tester,
  ) async {
    final scope = await createTestOrbitalScope();
    addTearDown(scope.dispose);
    await pumpWithOrbitalScope(
      tester,
      scope: scope,
      child: const FollowFlightButton(flightNumber: 'Orbitair 4242'),
    );
    await tester.tap(find.text('Follow flight Orbitair 4242'));
    await tester.pump();
    expect(find.text('Following Orbitair 4242'), findsOneWidget);
    expect(
      scope.get<FlightWatcher>(key: OrbitalKey('Orbitair 4242')).following,
      isTrue,
    );
  });

  testWidgets(
    'C15 second tap re-registers and lands on the duplicate-binding exception',
    (tester) async {
      final eventLog = OrbitalEventLog();
      final scope = await createTestOrbitalScope(logger: eventLog.logger);
      addTearDown(scope.dispose);
      await pumpWithOrbitalScope(
        tester,
        scope: scope,
        child: const FollowFlightButton(flightNumber: 'Orbitair 4242'),
      );

      await tester.tap(find.text('Follow flight Orbitair 4242'));
      await tester.pump();
      expect(eventLog.named('duplicate_binding'), isEmpty);

      await tester.tap(find.text('Follow flight Orbitair 4242'));
      await tester.pump();

      // Orbital logs `duplicate_binding` right before it throws
      // OrbitalDuplicateBindingException, so the second tap must reach
      // register() rather than short-circuit on isRegistered().
      final duplicates = eventLog.named('duplicate_binding');
      expect(duplicates, hasLength(1));
      expect(
        duplicates.single.message,
        contains('FlightWatcher with key Orbitair 4242'),
      );
      expect(find.text('Already following Orbitair 4242'), findsOneWidget);
    },
  );

  test('C15 duplicate FlightWatcher registration throws', () async {
    final scope = await createTestOrbitalScope();
    addTearDown(scope.dispose);
    scope.register(
      OrbitalBinding.singleton<FlightWatcher>(
        (_) => FlightWatcher(flightNumber: 'Orbitair 4242')..follow(),
        key: OrbitalKey('Orbitair 4242'),
      ),
    );
    expect(
      () => scope.register(
        OrbitalBinding.singleton<FlightWatcher>(
          (_) => FlightWatcher(flightNumber: 'Orbitair 4242')..follow(),
          key: OrbitalKey('Orbitair 4242'),
        ),
      ),
      throwsA(isA<OrbitalDuplicateBindingException>()),
    );
  });
}
