import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/booking_module_lifecycle.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/booking_presentation_markers.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';
import 'booking_wizard_test_helpers.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets('R06 module scope appears on enter and onExit runs after leave', (
    tester,
  ) async {
    final log = OrbitalEventLog();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
        logger: log.logger,
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    expect(log.liveScopes, contains('module:/booking'));
    final lifecycle = tester
        .element(find.text('Book flight'))
        .getOrbital<BookingModuleLifecycle>();
    expect(lifecycle.initCount, 1);
    expect(lifecycle.exitCount, 0);
    await fillBookingFlightStep(tester);
    await tester.tap(find.text('Finish booking'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(lifecycle.exitCount, 1);
    expect(log.liveScopes, isNot(contains('module:/booking')));
  });

  testWidgets('R09 flight step receives TripSummary route arguments', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final summary = tripSummaryFromDetail(
      tripId: 'qxx-qxm-2027',
      title: 'Vexley → Spires',
      routeLabel: 'Orbitair QXN → QXM',
      flightNumber: 'Orbitair 1234',
      priceEurCents: 450_000,
    );
    await testDelegate(tester).pushNamed('/booking/flight', arguments: summary);
    await tester.pumpAndSettle();
    expect(find.text('Vexley → Spires'), findsOneWidget);
    expect(find.textContaining('Orbitair 1234'), findsOneWidget);
  });

  testWidgets('R12 popUntil Back to flight step from review', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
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
    expect(find.text('Review booking'), findsOneWidget);

    await tester.tap(find.text('Back to flight step'));
    await tester.pumpAndSettle();

    expect(find.text('Book flight'), findsOneWidget);
    expect(find.text('Review booking'), findsNothing);
    expect(find.byKey(const Key('booking_traveler_name')), findsOneWidget);
    expect(
      testDelegate(tester).currentConfiguration,
      Uri.parse('/booking/flight'),
    );
  });

  testWidgets('X10 R12 Cancel uses delegate URI navigation to /app', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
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
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Lost in transit'), findsNothing);
    expect(find.text('Your trips'), findsOneWidget);
    expect(find.text('Book flight'), findsNothing);
    // Orbital 0.6.0 (X10): the /app shell syncs the host URI to its active
    // branch, so Cancel → /app reports the initial branch /trips.
    expect(testDelegate(tester).currentConfiguration, Uri.parse('/trips'));
  });

  testWidgets('Q01 Cancel closes OfflineQuoteCache before navigating to /app', (
    tester,
  ) async {
    _CancelOrderSpyCache? spy;
    final bookingWithSpy = bookingModuleWithOfflineQuoteCache(() {
      spy = _CancelOrderSpyCache(
        () => testDelegate(tester).engine.stack.last.context.uri.path,
      );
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
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(spy!.topRouteWhenCloseStarted, startsWith('/booking'));
    expect(find.text('Your trips'), findsOneWidget);
    // Orbital 0.6.0 (X10): the /app shell syncs the host URI to its active
    // branch, so Cancel → /app reports the initial branch /trips.
    expect(testDelegate(tester).currentConfiguration, Uri.parse('/trips'));
    expect(spy!.closed, isTrue);
  });

  testWidgets('R12 Finish opens /bookings/:bookingId receipt', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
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
    final cache = tester
        .element(find.text('Review booking'))
        .getOrbital<OfflineQuoteCache>();
    await tester.tap(find.text('Finish booking'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Booking issued'), findsOneWidget);
    expect(find.textContaining('OB-QXN-QXM-'), findsOneWidget);
    expect(cache.closed, isTrue);
  });

  testWidgets('R12 Open ticket navigates via delegate to boarding route', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule, ticketsModule],
        initialUri: '/bookings/OB-QXN-QXM-1104',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open ticket'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Boarding OB-PASS-QXN-QXM-1104'), findsOneWidget);
    await leaveTicketRoute(tester);
  });

  testWidgets('R20 PriceLockMiddleware redirects when lock=blocked', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    await tester.enterText(find.byType(TextField), 'Sample Traveler');
    await tester.pump();
    await testDelegate(tester).pushNamed('/booking/review?lock=blocked');
    for (var i = 0; i < 50; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      final uri = testDelegate(tester).currentConfiguration;
      if (uri == Uri.parse('/booking/flight') &&
          find.text('Finish booking').evaluate().isEmpty &&
          find.textContaining('Locked price').evaluate().isEmpty) {
        break;
      }
    }
    expect(
      testDelegate(tester).currentConfiguration,
      Uri.parse('/booking/flight'),
    );
    expect(find.text('Finish booking'), findsNothing);
    expect(find.textContaining('Locked price'), findsNothing);
    expect(find.text('Review booking'), findsNothing);
  }, timeout: const Timeout(Duration(seconds: 8)));

  testWidgets('price lock caches quote in OfflineQuoteCache', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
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
    final cache = tester
        .element(find.text('Review booking'))
        .getOrbital<OfflineQuoteCache>();
    final snapshot = cache.snapshot;
    expect(snapshot, isNotNull);
    expect(snapshot!.tripId, 'qxx-qxm-2027');
    expect(snapshot.passengerName, 'Sample Traveler');
    expect(snapshot.priceEurCents, 248_000);
  });

  testWidgets('R23 review page uses page-level presentation overrides', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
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
    final marker = BookingPresentationMarker.maybeOf(
      tester.element(find.text('Review booking')),
    );
    expect(marker?.label, 'booking factory: page');
  });

  testWidgets('C07 leaving wizard calls OfflineQuoteCache.close on Finish', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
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
    final cache = tester
        .element(find.text('Review booking'))
        .getOrbital<OfflineQuoteCache>();
    expect(cache.closed, isFalse);
    await tester.tap(find.text('Finish booking'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(cache.closed, isTrue);
  });

  testWidgets('C07 leaving wizard calls OfflineQuoteCache.close on Cancel', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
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
    final cache = tester
        .element(find.text('Review booking'))
        .getOrbital<OfflineQuoteCache>();
    expect(cache.closed, isFalse);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 200));
    expect(cache.closed, isTrue);
    expect(cache.snapshot, isNull);
  });

  testWidgets('scope disposal creates a new wizard controller on re-entry', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    final first = tester
        .element(find.text('Book flight'))
        .getOrbital<BookingWizardController>();
    await fillBookingFlightStep(tester);
    await tester.tap(find.text('Finish booking'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await testDelegate(tester).pushNamed('/trips/qxx-qxm-2027');
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    final second = tester
        .element(find.text('Book flight'))
        .getOrbital<BookingWizardController>();
    expect(identical(first, second), isFalse);
  });

  testWidgets('wizard keeps passenger name when returning from review', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    await tester.enterText(find.byType(TextField), 'Sample Traveler');
    await tester.pump();
    await tester.tap(find.text('Continue to review'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Sample Traveler'), findsOneWidget);
  });
}

/// Records delegate configuration when [close] runs (Q01).
class _CancelOrderSpyCache extends OfflineQuoteCache {
  _CancelOrderSpyCache(this._topRoute);

  final String Function() _topRoute;
  String? topRouteWhenCloseStarted;

  @override
  Future<void> close() {
    topRouteWhenCloseStarted ??= _topRoute();
    return super.close();
  }
}
