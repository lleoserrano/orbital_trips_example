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

/// Names of the scopes [log] saw created and not yet disposed.
Set<String> _liveScopes(OrbitalEventLog log) {
  final live = <String>{};
  for (final event in log.events) {
    final name = event.details['scopeName'] as String?;
    if (name == null) continue;
    if (event.name == OrbitalLogEventName.scopeCreated) live.add(name);
    if (event.name == OrbitalLogEventName.scopeDisposed) live.remove(name);
  }
  return live;
}

void main() {
  testWidgets('signed-out cold start on the shell redirects to sign-in', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(modules: [authModule, tripsShellModule], initialUri: '/app'),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(find.byType(TripsFloatingNavBar), findsNothing);
  });

  testWidgets('sign-out returns to sign-in with no branch scopes left, and '
      'signing back in mounts fresh branches (R46)', (tester) async {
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
    await tester.pumpAndSettle();

    final branchScopes = _liveScopes(
      log,
    ).where((name) => name.startsWith('shell-branch:'));
    expect(branchScopes, hasLength(4));
    expect(restClient.calls, 4);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(session.isLoggedIn, isFalse);
    expect(
      find.text('Pick up your trips where you left them.'),
      findsOneWidget,
    );
    expect(find.byType(TripsFloatingNavBar), findsNothing);
    expect(shellController.currentShell, isNull);
    expect(
      _liveScopes(log).where((name) => name.startsWith('shell-branch:')),
      isEmpty,
    );
    expect(testDelegate(tester).debugSnapshot().shellBranchCount, -1);

    // Nothing survived: after the sign-in request, every tab fetches again
    // for the next traveler.
    await logIn(tester);
    expect(find.text('Your trips'), findsOneWidget);
    expect(restClient.calls, 4 + 1 + 4);
    expect(
      _liveScopes(log).where((name) => name.startsWith('shell-branch:')),
      hasLength(4),
    );
  });
}
