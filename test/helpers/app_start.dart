import 'package:flutter_test/flutter_test.dart';

/// Waits out a cold start of the real app on `/splash`: the AppConfig fake
/// request (2s), then the splash hold (1.2s) and the route that follows.
///
/// The splash loading view animates indefinitely, so `pumpAndSettle` alone
/// would never return before AppConfig resolves.
Future<void> pumpPastSplash(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pumpAndSettle();
}
