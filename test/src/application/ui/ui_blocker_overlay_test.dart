import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_back_button_dispatcher.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_overlay.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_pop_guard.dart';

void main() {
  testWidgets('UI blocker overlay absorbs taps and blocks system back', (
    tester,
  ) async {
    final blocker = UiBlockerController();
    final backDispatcher = UiBlockerBackButtonDispatcher(blocker);
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: UiBlockerOverlay(
          controller: blocker,
          child: Navigator(
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/detail':
                  return MaterialPageRoute<void>(
                    settings: settings,
                    builder: (_) => UiBlockerPopGuard(
                      controller: blocker,
                      child: Scaffold(
                        body: ElevatedButton(
                          onPressed: () => taps++,
                          child: const Text('Second route'),
                        ),
                      ),
                    ),
                  );
                case '/':
                default:
                  return MaterialPageRoute<void>(
                    settings: const RouteSettings(name: '/'),
                    builder: (context) => UiBlockerPopGuard(
                      controller: blocker,
                      child: Scaffold(
                        body: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed('/detail');
                          },
                          child: const Text('Open detail'),
                        ),
                      ),
                    ),
                  );
              }
            },
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    expect(find.text('Second route'), findsOneWidget);

    blocker.show();
    await tester.pump();
    await tester.tap(find.text('Second route'), warnIfMissed: false);
    expect(taps, 0);

    expect(await backDispatcher.didPopRoute(), isTrue);
    expect(find.text('Second route'), findsOneWidget);

    blocker.hide();
    await tester.pump();
    final nav = Navigator.of(tester.element(find.text('Second route')));
    expect(await nav.maybePop(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Second route'), findsNothing);
    expect(find.text('Open detail'), findsOneWidget);

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second route'));
    expect(taps, 1);
  });
}
