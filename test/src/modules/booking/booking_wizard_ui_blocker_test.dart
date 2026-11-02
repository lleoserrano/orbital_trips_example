import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/test_router.dart';
import 'booking_wizard_test_helpers.dart';
import 'slow_booking_rest_client.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets('wizard Finish booking shows UI blocker during critical step', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule, bookingModule],
        initialUri: '/trips/lis-qxm-2027',
        session: AuthSessionController()..login(),
        restClient: SlowBookingCompleteRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await startBookingWizard(tester);
    await fillBookingFlightStep(tester);

    uiBlocker.hide();
    expect(uiBlocker.blocked, isFalse);
    await tester.tap(find.text('Finish booking'));
    await tester.pump();
    expect(uiBlocker.blocked, isTrue);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(uiBlocker.blocked, isFalse);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  });
}
