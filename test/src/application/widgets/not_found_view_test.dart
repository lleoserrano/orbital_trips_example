import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  testWidgets('a cold-start unknown link shows not-found, and "Go back" '
      'heads to the trips tab (here: through the sign-in guard)', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/no-such-place',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lost in transit'), findsOneWidget);
    expect(find.bySemanticsLabel('Lost in transit'), findsOneWidget);

    // Nothing underneath to pop to: fall back to the trips tab, which the
    // shell's guard sends to sign-in while signed out.
    await tester.tap(find.text('Go back'));
    await tester.pumpAndSettle();
    expect(find.text('Lost in transit'), findsNothing);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
  });

  // Every cold deep link shows not-found for its first frames (ORB-24), so
  // it has to fit a landscape phone at large text too.
  for (final (size, textScale) in [
    (const Size(844, 390), 2.0),
    (const Size(390, 844), 1.0),
  ]) {
    testWidgets('not-found fits ${size.width.toInt()}x${size.height.toInt()} '
        'at ${textScale}x text', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        testApp(
          modules: [authModule, tripsShellModule],
          initialUri: '/no-such-place',
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final media = MediaQuery.of(tester.element(find.text('Go back')));
      expect(media.size, size);
      expect(media.textScaler.scale(14), 14 * textScale);
      await tester.ensureVisible(find.text('Go back'));
      await tester.tap(find.text('Go back'));
      await tester.pumpAndSettle();
      expect(find.text('Lost in transit'), findsNothing);
    });
  }
}
