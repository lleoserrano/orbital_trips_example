import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/auth/app_shell_controller.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';

import 'helpers/app_start.dart';
import 'helpers/log_in.dart';

const _secret = 's3cr3t-qr';
const _replacement = 'orbit-board-OB-PASS-LIS-QXN-0312';

void main() {
  // AppRouter.tripsRouter and tripsLogger are app-wide singletons, so Flow 5
  // runs as one test against the real app.
  testWidgets('R38 R39 C23 R16 R49 Flow 5: deep link, replacement and blocked '
      'link never log the token, and the booking link opens the branch', (
    tester,
  ) async {
    final events = <OrbitalLogEvent>[];
    tripsLogger.addEventListener(events.add);
    final delegate = AppRouter.tripsRouter.routerDelegate;

    Future<void> settleLink(String link) async {
      await tester.binding.handlePushRoute(link);
      await tester.pump();
      // TicketCrypto warm-up: one fake request (2s) on the first visit.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
    }

    Future<void> settle(Future<void> navigation) async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await navigation;
      await tester.pumpAndSettle();
    }

    try {
      await tester.pumpWidget(const OrbitalTripsApp());
      await pumpPastSplash(tester);
      await tester.tap(find.text('Get started'));
      await tester.pumpAndSettle();
      await logIn(tester);

      await settleLink(
        'orbitaltrips:///tickets/OB-PASS-LIS-QXN-0312?token=$_secret',
      );
      expect(find.text('Boarding OB-PASS-LIS-QXN-0312'), findsOneWidget);
      expect(
        find.text('orbit-signing-v1:OB-PASS-LIS-QXN-0312'),
        findsOneWidget,
      );
      expect(
        delegate.debugSnapshot().currentUri.toString(),
        contains('token=$_secret'),
      );

      await settle(
        delegate.pushReplacementUri(
          Uri.parse('/tickets/OB-PASS-LIS-QXN-0312?token=$_replacement'),
        ),
      );
      expect(
        delegate.debugSnapshot().currentUri.toString(),
        contains('token=$_replacement'),
      );

      await tester.binding.handlePushRoute(
        'orbitaltrips:///tickets/OB-PASS-LIS-QXN-0312?token=wrong',
      );
      await tester.pump();
      // Shorter than the block snackbar's 4s, so it is still on screen.
      for (var frame = 0; frame < 5; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Boarding OB-PASS-LIS-QXN-0312'), findsOneWidget);
      expect(delegate.engine.lastBlocked, isNotNull);
      expect(delegate.engine.lastBlocked.toString(), isNot(contains('wrong')));
      expect(
        find.widgetWithText(SnackBar, 'Invalid or expired ticket'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();

      final logged = events.map((e) => '${e.message} ${e.details}').toList();
      expect(logged, isNotEmpty);
      for (final token in [_secret, _replacement, 'token=wrong']) {
        expect(logged.where((line) => line.contains(token)), isEmpty);
      }
      expect(
        logged.where(
          (line) => line.contains('/tickets/OB-PASS-LIS-QXN-0312?<redacted>'),
        ),
        isNotEmpty,
      );

      await settleLink('orbitaltrips:///bookings/OB-LIS-QXN-0312');
      expect(find.text('Booking issued'), findsOneWidget);
      expect(appShellController.currentShell!.activeIndex, 2);
      // The eager bookings list is still on its one fake request (2s).
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
    } finally {
      tripsLogger.removeEventListener(events.add);
      sessionTimeoutController.dispose();
    }
  });
}
