// ignore_for_file: experimental_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/widgets/trips_page_factory.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

double _easeOutAt(double t) => Curves.easeOutCubic.transform(t);

Future<void> _pushFactoryPage(
  WidgetTester tester,
  Page<void> Function({required LocalKey key, required Widget child}) factory,
) async {
  final navigatorKey = GlobalKey<NavigatorState>();
  await tester.pumpWidget(
    MaterialApp(
      navigatorKey: navigatorKey,
      home: const Scaffold(body: Text('Home')),
    ),
  );
  await tester.pumpAndSettle();
  final route =
      factory(
            key: const ValueKey('p'),
            child: const Scaffold(body: Center(child: Text('Page'))),
          ).createRoute(navigatorKey.currentContext!)
          as PageRouteBuilder<void>;
  navigatorKey.currentState!.push(route);
  // Transition in progress: the page already mounts (pageBuilder runs
  // immediately).
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('tripsPageFactory uses branded fade and vertical slide timings', (
    tester,
  ) async {
    await _pushFactoryPage(tester, tripsPageFactory);
    expect(find.text('Page'), findsOneWidget);

    final pageRoute =
        ModalRoute.of(tester.element(find.text('Page')))!
            as PageRouteBuilder<void>;
    expect(pageRoute.transitionDuration, const Duration(milliseconds: 320));
    expect(
      pageRoute.reverseTransitionDuration,
      const Duration(milliseconds: 220),
    );

    await tester.pump(const Duration(milliseconds: 160));
    final t = _easeOutAt(160 / 320);
    final fadeFinder = find.ancestor(
      of: find.text('Page'),
      matching: find.byType(FadeTransition),
    );
    final fade = tester.widget<FadeTransition>(fadeFinder);
    expect(fade.opacity.value, closeTo(t, 0.02));

    final slide = tester.widget<SlideTransition>(
      find.descendant(of: fadeFinder, matching: find.byType(SlideTransition)),
    );
    expect(slide.position.value.dy, closeTo(0.03 * (1 - t), 0.002));
    expect(slide.position.value.dx, 0);

    await tester.pumpAndSettle();
  });

  testWidgets('tripsTabPageFactory slides horizontally without a page fade', (
    tester,
  ) async {
    await _pushFactoryPage(tester, tripsTabPageFactory);

    final pageRoute =
        ModalRoute.of(tester.element(find.text('Page')))!
            as PageRouteBuilder<void>;
    expect(pageRoute.transitionDuration, const Duration(milliseconds: 260));
    expect(
      pageRoute.reverseTransitionDuration,
      const Duration(milliseconds: 200),
    );

    await tester.pump(const Duration(milliseconds: 130));
    expect(
      find.ancestor(
        of: find.text('Page'),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );

    final t = _easeOutAt(130 / 260);
    final slide = tester.widget<SlideTransition>(
      find.ancestor(
        of: find.text('Page'),
        matching: find.byType(SlideTransition),
      ),
    );
    expect(slide.position.value.dx, closeTo(1 - t, 0.02));
    expect(slide.position.value.dy, 0);

    await tester.pumpAndSettle();
  });

  test('the trips shell sets the tab pageFactory for every branch', () {
    final shell = tripsShellModule.routes.single as OrbitalShellRoute;
    expect(shell.pageFactory, same(tripsTabPageFactory));
  });
}
