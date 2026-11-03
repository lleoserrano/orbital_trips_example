import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/app_text_scale_shell.dart';

void main() {
  testWidgets('ORB-15 text scale is clamped to 1.1 in Material entrypoint', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      const MaterialApp(
        home: AppTextScaleShell(child: Scaffold(body: Text('Probe'))),
      ),
    );
    await tester.pump();

    final media = MediaQuery.of(tester.element(find.text('Probe')));
    expect(
      media.textScaler.scale(14),
      closeTo(14 * 1.1, 0.01),
      reason: 'Material builder clamps accessibility text scaling',
    );
  });
}
