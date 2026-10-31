import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/trips_page_factory.dart';

Future<void> _pushWith(
  WidgetTester tester,
  Page<void> Function({required LocalKey key, required Widget child}) factory,
) async {
  final navigatorKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      onGenerateRoute: (settings) => factory(
        key: ValueKey(settings.name),
        child: const Scaffold(body: Center(child: Text('Page'))),
      ).createRoute(navigatorKey.currentContext!),
    ),
  );
}

void main() {
  for (final (name, factory) in [
    ('tripsPageFactory', tripsPageFactory),
    ('tripsTabPageFactory', tripsTabPageFactory),
  ]) {
    testWidgets('$name mounts the page during and after its transition', (
      tester,
    ) async {
      await _pushWith(tester, factory);
      // pageBuilder runs right away, so the page is there mid-transition.
      await tester.pump();
      expect(find.text('Page'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Page'), findsOneWidget);
    });
  }

  test('both page factories preserve the page key', () {
    const key = ValueKey('k');
    expect(tripsPageFactory(key: key, child: const SizedBox()).key, key);
    expect(tripsTabPageFactory(key: key, child: const SizedBox()).key, key);
  });
}
