import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/startup_error_view.dart';

void main() {
  testWidgets('R30 StartupErrorView custom onRetry runs when tapped', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: StartupErrorView(
          error: StateError('sample startup failure'),
          onRetry: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(retried, isTrue, reason: 'custom retry callback must run');
  });
}
