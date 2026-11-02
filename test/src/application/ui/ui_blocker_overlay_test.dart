import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_overlay.dart';

void main() {
  testWidgets('UI blocker overlay absorbs taps and blocks system back', (
    tester,
  ) async {
    final blocker = UiBlockerController();
    var taps = 0;
    var popped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: UiBlockerOverlay(
          controller: blocker,
          child: Navigator(
            onDidRemovePage: (route) {
              popped = true;
            },
            pages: [
              MaterialPage(
                child: Builder(
                  builder: (context) => Scaffold(
                    body: ElevatedButton(
                      onPressed: () => taps++,
                      child: const Text('Tap me'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    blocker.show();
    await tester.pump();
    await tester.tap(find.text('Tap me'), warnIfMissed: false);
    expect(taps, 0);

    Navigator.of(tester.element(find.text('Tap me'))).maybePop();
    await tester.pump();
    expect(popped, isFalse);

    blocker.hide();
    await tester.pump();
    await tester.tap(find.text('Tap me'));
    expect(taps, 1);
  });
}
