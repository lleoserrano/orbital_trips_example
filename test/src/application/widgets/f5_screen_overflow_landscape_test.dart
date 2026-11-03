import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/onboarding/onboarding_module.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/overflow_layout_test_helpers.dart';
import '../../../helpers/test_router.dart';

const _timeout = Timeout(Duration(seconds: 30));

void main() {
  for (final (size, textScale) in overflowTestViews) {
    final view = describeOverflowView(size, textScale);

    testWidgets(
      'F5 settings and error pages fit in the shell, $view',
      timeout: _timeout,
      (tester) async {
        useOverflowTestView(tester, size, textScale);
        for (final (uri, loaded) in [
          ('/viagens', find.text('Lost in transit')),
          (
            '/splash?failStartup=1',
            find.textContaining('Startup configuration failed'),
          ),
          ('/profile/settings', find.text('Settings')),
          (
            '/profile/settings/notification-preferences',
            find.text('Notifications'),
          ),
          ('/profile/settings/privacy', find.text('Log level preset')),
        ]) {
          final modules = uri.startsWith('/splash')
              ? [splashModule, onboardingModule, authModule]
              : [authModule, tripsShellModule];
          final session = uri.startsWith('/splash')
              ? null
              : (AuthSessionController()..login());
          final errors = await captureLayoutErrors(() async {
            await tester.pumpWidget(
              testApp(
                modules: modules,
                initialUri: uri,
                session: session,
                restClient: FlakyRestClient(),
              ),
            );
            await pumpRouteSettled(tester);
            if (uri.startsWith('/splash') || uri == '/viagens') {
              await tester.pumpAndSettle();
            } else {
              await tester.pump(const Duration(seconds: 2));
              await tester.pumpAndSettle();
            }
            expect(loaded, findsOneWidget, reason: 'route $uri must load');
          });
          expect(errors, isEmpty, reason: 'route $uri at $view');
        }
      },
    );
  }
}
