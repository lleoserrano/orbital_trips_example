import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_trip_list.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('shows a labelled loader, then the trips placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(modules: [tripsModule], initialUri: '/trips'),
    );
    // The fake fetch takes 2s, so the loader is still up.
    await pumpRouteSettled(tester);
    expect(find.byType(SkeletonTripList), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('Your trips'), findsOneWidget);
  });

  testWidgets('a failed load shows a friendly error and "Try again" '
      'recovers', (tester) async {
    final restClient = FlakyRestClient(failures: 1);
    await tester.pumpWidget(
      testApp(
        modules: [tripsModule],
        initialUri: '/trips',
        restClient: restClient,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining("We couldn't load your trips"), findsOneWidget);
    expect(find.textContaining('offline'), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Your trips'), findsOneWidget);
    expect(restClient.calls, 2);
  });
}
