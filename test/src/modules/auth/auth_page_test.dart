import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/lab/lab_module.dart';

import '../../../helpers/sign_in.dart';
import '../../../helpers/test_router.dart';

const _fakeRequest = Duration(seconds: 2);

void main() {
  testWidgets('empty fields show inline errors and nothing is submitted', (
    tester,
  ) async {
    final session = AuthSessionController();
    await tester.pumpWidget(
      testApp(modules: [authModule], initialUri: '/auth', session: session),
    );
    await tester.pumpAndSettle();

    // A cold start onto /auth has nothing to go back to.
    expect(find.byTooltip('Back'), findsNothing);

    await submitSignIn(tester, email: 'not-an-email', passcode: '');
    expect(
      find.text('Enter an email address, like traveler@example.com'),
      findsOneWidget,
    );
    expect(find.text('Enter your passcode'), findsOneWidget);
    expect(session.isLoggedIn, isFalse);
  });

  testWidgets('a wrong passcode shows the error and keeps the form', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(modules: [authModule], initialUri: '/auth'),
    );
    await tester.pumpAndSettle();

    await submitSignIn(tester, passcode: '000000');
    await tester.pumpAndSettle();

    expect(
      find.text('That passcode didn\'t match. Use 123456.'),
      findsOneWidget,
    );
    expect(find.text('Sign in'), findsWidgets);
  });

  testWidgets('submitting from the keyboard signs in, shows progress, and '
      'returns to redirectTo', (tester) async {
    final session = AuthSessionController();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, labModule],
        initialUri: '/auth?redirectTo=%2Flab',
        session: session,
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth-email')),
      'traveler@example.com',
    );
    await tester.enterText(find.byKey(const Key('auth-passcode')), '123456');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    // The button turns into a labelled progress indicator while the fake
    // request runs (FlakyRestClient answers instantly, so pump once more).
    expect(find.bySemanticsLabel('Signing in'), findsOneWidget);
    await tester.pump(_fakeRequest);
    await tester.pumpAndSettle();

    expect(session.isLoggedIn, isTrue);
    expect(find.text('Lab'), findsOneWidget);
  });
}
