import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/config/app_config.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/log_in.dart';
import '../../../helpers/test_router.dart';

const _fakeRequest = Duration(seconds: 2);
const _splashHold = Duration(milliseconds: 1200);
const _profileBranchIndex = 3;

List<String> _branchStackUris(AppShellController shellController, int index) {
  final shell = shellController.currentShell!;
  final dynamic controller = shell;
  final dynamic engine = controller.branchEngines[index];
  return [
    for (final entry in engine.debugSnapshot().stackEntries as List)
      '${entry.uri}',
  ];
}

void main() {
  testWidgets(
    'R11 context pushNamed, pushReplacementNamed, pushNamedAndRemoveAll '
    'and pop update stackEntries uris',
    (tester) async {
      final shellController = AppShellController();
      await tester.pumpWidget(
        testApp(
          modules: [
            splashModule,
            onboardingModule,
            authModule,
            tripsShellModule,
          ],
          initialUri: '/splash',
          restClient: FlakyRestClient(),
          shellController: shellController,
          appConfigRepository: FakeAppConfigRepository(
            const AppConfig(onboardingEnabled: true, channel: 'preview'),
          ),
        ),
      );
      await pumpRouteSettled(tester);
      await tester.pump(_fakeRequest);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(_splashHold);
      await tester.pumpAndSettle();

      var delegate = testDelegate(tester);
      expect(delegate.debugSnapshot().stackEntries.map((entry) => entry.uri), [
        '/onboarding',
      ]);

      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      delegate = testDelegate(tester);
      expect(delegate.debugSnapshot().stackEntries.map((entry) => entry.uri), [
        '/onboarding',
        '/auth',
      ]);

      await logIn(tester);
      delegate = testDelegate(tester);
      expect(delegate.debugSnapshot().stackEntries.map((entry) => entry.uri), [
        '/app',
      ]);
      expect(find.byType(TripsFloatingNavBar), findsOneWidget);

      await tester.tap(find.byTooltip('Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Notifications'), findsOneWidget);
      delegate = testDelegate(tester);
      expect(_branchStackUris(shellController, _profileBranchIndex), [
        '/profile',
        '/profile/settings',
      ]);

      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();
      expect(_branchStackUris(shellController, _profileBranchIndex), [
        '/profile',
      ]);
      expect(find.text('Avery Voyager'), findsOneWidget);
    },
  );
}
