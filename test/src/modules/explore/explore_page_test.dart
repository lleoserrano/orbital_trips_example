import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/explore/explore_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('shows a labelled loader, then the explore placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(modules: [exploreModule], initialUri: '/explore'),
    );
    // The fake fetch takes 2s, so the loader is still up.
    await pumpRouteSettled(tester);
    expect(find.bySemanticsLabel('Loading destinations'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Find your next stop'), findsOneWidget);
  });

  testWidgets('a failed load shows a friendly error and "Try again" '
      'recovers', (tester) async {
    final restClient = FlakyRestClient(failures: 1);
    await tester.pumpWidget(
      testApp(
        modules: [exploreModule],
        initialUri: '/explore',
        restClient: restClient,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining("We couldn't load destinations"),
      findsOneWidget,
    );
    expect(find.textContaining('offline'), findsNothing);

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next stop'), findsOneWidget);
    expect(restClient.calls, 2);
  });
}
