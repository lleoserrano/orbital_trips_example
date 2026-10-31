import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/friendly_error_view.dart';

FlutterErrorDetails _details([String message = 'sample failure']) =>
    FlutterErrorDetails(
      exception: StateError(message),
      stack: StackTrace.empty,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows a friendly headline instead of the red error screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FriendlyErrorView(details: _details())),
      ),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Restarting the app should fix it.'), findsOneWidget);
    expect(find.textContaining('sample failure'), findsOneWidget);
  });

  testWidgets('uses the compact badge layout in tight spaces', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 120,
            height: 120,
            child: FriendlyErrorView(details: _details('compact')),
          ),
        ),
      ),
    );

    expect(find.text('Something went wrong'), findsNothing);
    expect(find.textContaining('compact'), findsOneWidget);
  });

  testWidgets('long press copies the exception to the clipboard', (
    tester,
  ) async {
    String? clipboardText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboardText = call.arguments['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: FriendlyErrorView(details: _details('copy me'))),
      ),
    );

    await tester.longPress(find.byType(GestureDetector));
    await tester.pumpAndSettle();

    expect(clipboardText, contains('copy me'));
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2600));
    expect(find.byIcon(Icons.priority_high_rounded), findsOneWidget);
  });
}
