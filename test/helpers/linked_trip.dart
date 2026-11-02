import 'package:flutter_test/flutter_test.dart';

import 'test_router.dart';

/// From the Trips tab of the real shell: opens [title], then switches to
/// Bookings, which must show exactly one "Linked trip" line for it (S04/R47).
Future<void> expectOpenedTripLinkedInBookings(
  WidgetTester tester, {
  String title = 'Vexley → Spires',
}) async {
  await openTripFromList(tester, title);
  await tester.tap(find.byTooltip('Bookings'));
  await tester.pumpAndSettle();
  expect(find.text('Your bookings'), findsOneWidget);
  expect(find.textContaining('Linked trip'), findsOneWidget);
  expect(find.text('Linked trip: $title'), findsOneWidget);
}
