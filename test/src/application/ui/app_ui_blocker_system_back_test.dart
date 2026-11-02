import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_overlay.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_pop_guard.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';
import '../../modules/booking/booking_wizard_test_helpers.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets('production app blocks system back while UI blocker is active', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/qxx-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: FlakyRestClient(),
        mountProductionUiBlocker: true,
      ),
    );
    expect(find.byType(UiBlockerOverlay), findsOneWidget);
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);

    uiBlocker.show();
    await tester.pump();

    final blockedPop = await tester.binding.handlePopRoute();
    expect(blockedPop, isTrue);
    await tester.pump();
    expect(find.text('Book flight'), findsOneWidget);

    uiBlocker.hide();
    await tester.pump();
    final allowedPop = await tester.binding.handlePopRoute();
    expect(allowedPop, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('Book flight'), findsNothing);
  });

  testWidgets(
    'M05b Navigator.maybePop does not pop routed page while UI blocker active',
    (tester) async {
      await tester.pumpWidget(
        testApp(
          modules: [authModule, tripsShellModule, bookingModule],
          initialUri: '/trips/qxx-qxm-2027',
          session: AuthSessionController()..login(),
          restClient: FlakyRestClient(),
          mountProductionUiBlocker: true,
        ),
      );
      await pumpRouteSettled(tester);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await startBookingWizard(tester);
      expect(find.byType(UiBlockerPopGuard), findsWidgets);

      uiBlocker.show();
      await tester.pump();

      final nav = Navigator.of(
        tester.element(
          find.ancestor(
            of: find.text('Book flight'),
            matching: find.byType(UiBlockerPopGuard),
          ),
        ),
      );
      expect(await nav.maybePop(), isTrue);
      await tester.pump();
      expect(find.text('Book flight'), findsOneWidget);

      uiBlocker.hide();
      await tester.pump();
      expect(await nav.maybePop(), isTrue);
      await tester.pumpAndSettle();
      expect(find.text('Book flight'), findsNothing);
    },
  );
}
