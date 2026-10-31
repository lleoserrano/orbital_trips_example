import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/error_retry_view.dart';

void main() {
  testWidgets('shows the message and fires onRetry when Try again is tapped', (
    tester,
  ) async {
    var retries = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorRetryView(
            message: 'Could not load your trips.',
            onRetry: () => retries++,
          ),
        ),
      ),
    );

    expect(find.text('Could not load your trips.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(retries, 1);
  });
}
