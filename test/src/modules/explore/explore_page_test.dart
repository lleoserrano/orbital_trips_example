import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_explore.dart';
import 'package:orbital_trips_example/src/modules/explore/explore_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('shows a labelled loader, then the explore placeholder', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(modules: [exploreModule], initialUri: '/explore'),
    );
    await pumpRouteSettled(tester);
    expect(find.byType(SkeletonExplore), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Find your next stop'), findsOneWidget);
  });

  testWidgets('opens About from the explore app bar', (tester) async {
    await tester.pumpWidget(
      testApp(modules: [exploreModule], initialUri: '/explore'),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    // Let the weather request (C12) finish so no timer outlives the test.
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no DI scope'), findsOneWidget);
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

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Find your next stop'), findsOneWidget);
    // Two destination fetches plus the single weather request (C12).
    expect(restClient.calls, 3);
  });
}
