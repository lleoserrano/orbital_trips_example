import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/bookings/bookings_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';
import 'booking_wizard_test_helpers.dart';
import 'exception_booking_rest_client.dart';
import 'price_lock_failure_rest_client.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets('R09 Book this trip on trip detail opens booking flight', (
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
    await tester.tap(find.text('Book this trip'));
    await tester.pumpAndSettle();
    expect(find.text('Book flight'), findsOneWidget);
    expect(find.text('Waiting for trip summary…'), findsNothing);
    expect(find.byKey(const Key('booking_traveler_name')), findsOneWidget);
    expect(find.text('Vexley → Spires'), findsOneWidget);
  });

  testWidgets('flight AppBar close cancels wizard via delegate', (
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
    await tester.tap(find.byTooltip('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Lost in transit'), findsNothing);
    expect(find.text('Your trips'), findsOneWidget);
  });

  testWidgets('review shows error message after failed finish', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: PriceLockFailureRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    await fillBookingFlightStep(tester);
    await tester.tap(find.text('Finish booking'));
    await tester.pumpAndSettle();
    expect(find.text('Price lock failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(uiBlocker.blocked, isFalse);
  });

  testWidgets('review shows Booking failed for non-StateError finish', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: ExceptionBookingRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    await fillBookingFlightStep(tester);
    await tester.tap(find.text('Finish booking'));
    await tester.pumpAndSettle();
    expect(find.text('Booking failed'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('review Retry returns to ready after error', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: PriceLockFailureRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    await fillBookingFlightStep(tester);
    await tester.tap(find.text('Finish booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.text('Finish booking'), findsOneWidget);
    expect(find.text('Price lock failed'), findsNothing);
  });

  testWidgets('review Cancel on error screen abandons wizard', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: PriceLockFailureRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    await fillBookingFlightStep(tester);
    await tester.tap(find.text('Finish booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    // Orbital 0.6.0 (X10): the /app shell syncs the host URI to its active
    // branch, so Cancel → /app reports the initial branch /trips.
    expect(testDelegate(tester).currentConfiguration, Uri.parse('/trips'));
  });

  testWidgets('R12 Share on issued booking uses ShareDraft factory', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingsModule],
        initialUri: '/bookings/OB-QXN-QXM-1104',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'Share OB-QXN-QXM-1104 · Orbitair booking share draft',
      ),
      findsOneWidget,
    );
  });

  testWidgets('issued booking Back pops when stack allows', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingsModule],
        initialUri: '/bookings',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    await testDelegate(tester).pushUri(Uri.parse('/bookings/OB-QXN-QXM-1104'));
    await tester.pumpAndSettle();
    expect(find.text('Booking issued'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Booking issued'), findsNothing);
  });

  testWidgets('Finish wizard leaves issued page without stack to pop', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule, bookingsModule],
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
    await tester.tap(find.text('Finish booking'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings'), findsOneWidget);
  });

  testWidgets('synthetic ticket for wizard booking id shows QXN route', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingsModule],
        initialUri: '/bookings/OB-QXN-QXM-1101/ticket',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ticket OB-QXN-QXM-1101'), findsOneWidget);
    expect(find.text('QXN → QXM'), findsOneWidget);
  });

  testWidgets('X02 deep-linked ticket Back replaces with bookings list', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingsModule],
        initialUri: '/bookings/OB-QXN-QXM-1104/ticket',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings'), findsOneWidget);
  });
}
