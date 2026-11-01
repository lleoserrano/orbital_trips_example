import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/trips/domain/services/flight_watcher.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/follow_flight_button.dart';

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
      child: const FollowFlightButton(flightNumber: 'TP9999'),
    );
    await tester.tap(find.text('Follow flight TP9999'));
    await tester.pump();
    expect(find.text('Following TP9999'), findsOneWidget);
    expect(
      scope.get<FlightWatcher>(key: OrbitalKey('TP9999')).following,
      isTrue,
    );
  });

  test('C15 duplicate FlightWatcher registration throws', () async {
    final scope = await createTestOrbitalScope();
    addTearDown(scope.dispose);
    scope.register(
      OrbitalBinding.singleton<FlightWatcher>(
        (_) => FlightWatcher(flightNumber: 'TP9999')..follow(),
        key: OrbitalKey('TP9999'),
      ),
    );
    expect(
      () => scope.register(
        OrbitalBinding.singleton<FlightWatcher>(
          (_) => FlightWatcher(flightNumber: 'TP9999')..follow(),
          key: OrbitalKey('TP9999'),
        ),
      ),
      throwsA(isA<OrbitalDuplicateBindingException>()),
    );
  });
}
