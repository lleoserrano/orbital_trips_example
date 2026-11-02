import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';

import '../../../helpers/test_router.dart';

Future<void> startBookingWizard(WidgetTester tester) async {
  OfflineQuoteCache.resetCloseCallCountForTest();
  final summary = tripSummaryFromDetail(
    tripId: 'lis-tyo-2027',
    title: 'Lisbon → Tokyo',
    routeLabel: 'Orbitair QXN → QXM',
    flightNumber: 'Orbitair 1234',
    priceEurCents: 248_000,
  );
  await testDelegate(tester).pushNamed('/booking/flight', arguments: summary);
  await tester.pumpAndSettle();
  expect(find.text('Book flight'), findsOneWidget);
}

Future<void> fillBookingFlightStep(WidgetTester tester) async {
  const field = Key('booking_traveler_name');
  await tester.enterText(find.byKey(field), 'Sample Traveler');
  await tester.pump();
  await tester.tap(find.text('Continue to review'));
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}
