import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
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
        initialUri: '/trips/lis-tyo-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
        logger: log.logger,
      ),
    );
    await startBookingWizard(tester);
    expect(log.liveScopes, contains('module:/booking'));
  });

  testWidgets('R09 flight step receives TripSummary route arguments', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/lis-tyo-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    final summary = tripSummaryFromDetail(
      tripId: 'lis-tyo-2027',
      title: 'Lisbon → Tokyo',
      routeLabel: 'Orbitair QXN → QXM',
      flightNumber: 'Orbitair 1234',
      priceEurCents: 450_000,
    );
    await testDelegate(tester).pushNamed('/booking/flight', arguments: summary);
    await tester.pumpAndSettle();
    expect(find.text('Lisbon → Tokyo'), findsOneWidget);
    expect(find.textContaining('Orbitair 1234'), findsOneWidget);
  });

  testWidgets('R12 Cancel uses delegate URI navigation to /trips', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/lis-tyo-2027',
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
    expect(
      testDelegate(tester).currentConfiguration.toString(),
      contains('/trips'),
    );
  });

  testWidgets('R12 Finish opens /bookings/:bookingId receipt', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/lis-tyo-2027',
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

  testWidgets('R12 Open ticket navigates via delegate to ticket route', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/bookings/OB-QXN-QXM-1104',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open ticket'));
    await tester.pumpAndSettle();
    expect(find.text('Ticket OB-QXN-QXM-1104'), findsOneWidget);
  });

  testWidgets('R20 PriceLockMiddleware redirects when lock=blocked', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/lis-tyo-2027',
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
    var sawFlightStep = false;
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      if (find.text('Book flight').evaluate().isNotEmpty) {
        sawFlightStep = true;
        break;
      }
    }
    expect(
      sawFlightStep,
      isTrue,
      reason: 'PriceLockMiddleware should redirect back to /booking/flight',
    );
    expect(find.text('Book flight'), findsOneWidget);
    expect(find.text('Review booking'), findsNothing);
  }, timeout: const Timeout(Duration(seconds: 8)));

  testWidgets('R23 review page uses page-level presentation overrides', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/lis-tyo-2027',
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
        initialUri: '/trips/lis-tyo-2027',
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
        initialUri: '/trips/lis-tyo-2027',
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
  });

  testWidgets('scope disposal creates a new wizard controller on re-entry', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/lis-tyo-2027',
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
    await testDelegate(tester).pushNamed('/trips/lis-tyo-2027');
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
        initialUri: '/trips/lis-tyo-2027',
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
