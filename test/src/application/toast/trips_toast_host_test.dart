import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/toast/trips_toast_controller.dart';
import 'package:orbital_trips_example/src/application/toast/trips_toast_host.dart';

void main() {
  testWidgets('R31 tapping toast card dismisses it', (tester) async {
    final controller = TripsToastController(
      duration: const Duration(milliseconds: 50),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            const SizedBox(),
            TripsToastOverlay(controller: controller),
          ],
        ),
      ),
    );

    controller.show(
      const TripsToast(message: 'No connection', kind: TripsToastKind.error),
    );
    await tester.pump();

    expect(find.text('No connection'), findsOneWidget);
    await tester.tap(find.text('No connection'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(controller.toasts, isEmpty);
    expect(find.text('No connection'), findsNothing);
  });
}
