import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/log_in.dart';
import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';

const _allBranchScopes = [
  'shell-branch:0',
  'shell-branch:1',
  'shell-branch:2',
  'shell-branch:3',
];

/// Names of the live shell branch scopes in [log].
Iterable<String> _liveBranchScopes(OrbitalEventLog log) =>
    log.liveScopes.where((name) => name.startsWith('shell-branch:'));

void main() {
  testWidgets('X10 branch URL sync /app reports active /trips tab URI', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/app',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    expect(testDelegate(tester).currentConfiguration, Uri.parse('/trips'));
  });

  // R17 covers a signed-out ticket deep link (redirect trail and return).
  // This pins the shell's own path, and what must NOT happen there: the
  // guard stops the navigation before the shell mounts, so no branch scope
  // is created and no tab fetches anything for a signed-out traveler.
  testWidgets('signed-out cold start on the shell redirects to '
      '/auth?redirectTo=/app before the shell mounts: no branch scope, no '
      'tab fetch, no nav bar', (tester) async {
    final log = OrbitalEventLog();
    final shellController = AppShellController();
    final restClient = FlakyRestClient();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/app',
        shellController: shellController,
        restClient: restClient,
        logger: log.logger,
      ),
    );
    await tester.pumpAndSettle();

    final target = Uri.parse(
      testDelegate(tester).currentConfiguration!.toString(),
    );
    expect(target.path, '/auth');
    expect(target.queryParameters, {'redirectTo': '/app'});
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(find.byType(TripsFloatingNavBar), findsNothing);

    expect(
      log
          .named(OrbitalLogEventName.scopeCreated)
          .map((event) => event.details['scopeName'])
          .where((name) => '$name'.startsWith('shell-branch:')),
      isEmpty,
    );
    expect(shellController.currentShell, isNull);
    expect(testDelegate(tester).debugSnapshot().shellBranchCount, -1);
    expect(restClient.calls, 0);
  });

  testWidgets('sign-out disposes every branch scope before it navigates to '
      'sign-in, and signing back in mounts fresh branches (R46)', (
    tester,
  ) async {
    final log = OrbitalEventLog();
    final session = AuthSessionController()..login();
    final shellController = AppShellController();
    final restClient = FlakyRestClient();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/app',
        session: session,
        shellController: shellController,
        restClient: restClient,
        logger: log.logger,
      ),
    );
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();

    expect(_liveBranchScopes(log), unorderedEquals(_allBranchScopes));
    // One fetch per tab plus Explore's weather request (C12).
    expect(restClient.calls, 5);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Avery Voyager'), findsOneWidget);
    final signOut = log.events.length;
    await tester.scrollUntilVisible(find.text('Sign out'), 200);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // The explicit disposeBranches() ran first: every branch scope is gone
    // before /auth is pushed (the shell unmount alone would dispose them
    // only after the navigation).
    expect(
      log.branchScopesDisposedBeforeNavigatingTo('/auth', from: signOut),
      unorderedEquals(_allBranchScopes),
    );

    expect(session.isLoggedIn, isFalse);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(find.byType(TripsFloatingNavBar), findsNothing);
    expect(shellController.currentShell, isNull);
    expect(_liveBranchScopes(log), isEmpty);
    expect(testDelegate(tester).debugSnapshot().shellBranchCount, -1);

    // Nothing survived: after the sign-in request, every tab fetches again
    // for the next traveler.
    await logIn(tester);
    expect(find.text('Your trips'), findsOneWidget);
    expect(restClient.calls, 5 + 1 + 5);
    expect(_liveBranchScopes(log), unorderedEquals(_allBranchScopes));
  });
}
