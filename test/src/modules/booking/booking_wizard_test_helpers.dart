import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';

import '../../../helpers/test_router.dart';

/// Same as [bookingModule] but builds [OfflineQuoteCache] with [createCache].
OrbitalModule bookingModuleWithOfflineQuoteCache(
  OfflineQuoteCache Function() createCache,
) {
  final bindings = <OrbitalBinding>[
    for (final binding in bookingModule.bindings)
      if (binding.valueType == OfflineQuoteCache)
        OrbitalBinding.singleton<OfflineQuoteCache>(
          (_) => createCache(),
          dispose: (cache) => cache.close(),
        )
      else
        binding,
  ];
  return OrbitalModule(
    path: bookingModule.path,
    middlewares: bookingModule.middlewares,
    onInit: bookingModule.onInit,
    onExit: bookingModule.onExit,
    pageFactory: bookingModule.pageFactory,
    asyncNavigationBuilder: bookingModule.asyncNavigationBuilder,
    bindings: bindings,
    routes: bookingModule.routes,
  );
}

Future<void> startBookingWizard(WidgetTester tester) async {
  final summary = tripSummaryFromDetail(
    tripId: 'qxx-qxm-2027',
    title: 'Vexley → Spires',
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
