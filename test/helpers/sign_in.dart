import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fills the sign-in form with a fictitious email and [passcode], then
/// taps "Sign in". Does not wait for the fake request.
Future<void> submitSignIn(
  WidgetTester tester, {
  String email = 'traveler@example.com',
  String passcode = '123456',
}) async {
  await tester.enterText(find.byKey(const Key('auth-email')), email);
  await tester.enterText(find.byKey(const Key('auth-passcode')), passcode);
  await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
  await tester.pump();
}

/// Signs in with the demo passcode, then waits for the fake sign-in request
/// (2s) and the landing tab's fake fetch (2s).
Future<void> signIn(WidgetTester tester) async {
  await submitSignIn(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}
