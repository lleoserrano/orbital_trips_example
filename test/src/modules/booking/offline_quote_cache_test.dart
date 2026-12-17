import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';
import 'booking_wizard_test_helpers.dart';

/// Counts how many times [OfflineQuoteCache.closed] is set to `true`.
class _CloseGuardSpyCache extends OfflineQuoteCache {
  int closedTrueWriteCount = 0;
  bool _closed = false;

  @override
  bool get closed => _closed;

  @override
  set closed(bool value) {
    if (value) {
      closedTrueWriteCount++;
    }
    _closed = value;
  }
}

OrbitalScope _bookingModuleScope(BuildContext context) {
  var scope = context.orbitalScope;
  while (scope.name != 'module:/booking') {
    scope = scope.parent!;
  }
  return scope;
}

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  test('OfflineQuoteCache.close is idempotent', () async {
    final cache = _CloseGuardSpyCache();
    cache.store(
      const QuoteSnapshot(
        tripId: 'qxx-qxm-2027',
        priceEurCents: 100,
        passengerName: 'Sample Traveler',
      ),
    );
    await cache.close();
    await cache.close();
    expect(cache.closed, isTrue);
    expect(cache.closedTrueWriteCount, 1);
    expect(cache.snapshot, isNull);
  });

  testWidgets(
    'Q16 OfflineQuoteCache closes once across Cancel and scope teardown',
    (tester) async {
      _CloseGuardSpyCache? spy;
      final bookingWithSpy = bookingModuleWithOfflineQuoteCache(() {
        spy = _CloseGuardSpyCache();
        return spy!;
      });

      await tester.pumpWidget(
        testApp(
          modules: [authModule, tripsShellModule, bookingWithSpy],
          initialUri: '/trips/qxx-qxm-2027',
          session: AuthSessionController()..login(),
          restClient: FlakyRestClient(),
        ),
      );
      await pumpRouteSettled(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await startBookingWizard(tester);
      await fillBookingFlightStep(tester);
      expect(spy!.snapshot, isNotNull);
      expect(spy!.closed, isFalse);

      final moduleScope = _bookingModuleScope(
        tester.element(find.text('Review booking')),
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      // Orbital 0.6.0 (X10): the /app shell syncs the host URI to its active
      // branch, so Cancel → /app reports the initial branch /trips.
      expect(testDelegate(tester).currentConfiguration, Uri.parse('/trips'));

      await moduleScope.dispose();
      await tester.pumpAndSettle();

      expect(spy!.closedTrueWriteCount, 1);
      expect(spy!.snapshot, isNull);
      expect(spy!.closed, isTrue);
    },
  );
}
