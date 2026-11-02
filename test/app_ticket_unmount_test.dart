import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/logging/auditing_log_store.dart';
import 'package:orbital_trips_example/src/application/session/session_timeout_controller.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';

import 'helpers/app_start.dart';
import 'helpers/log_in.dart';

void main() {
  testWidgets('unmounting the app disposes the ticket route and cancels its '
      '30s refresh timer', (tester) async {
    await tester.pumpWidget(OrbitalTripsApp(key: UniqueKey()));
    await pumpPastSplash(tester);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    await logIn(tester);

    await tester.binding.handlePushRoute(
      'orbitaltrips:///tickets/OB-PASS-QXX-QXN-0312'
      '?token=${TicketVaultImpl.sampleDeepLinkToken}',
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Boarding OB-PASS-QXX-QXN-0312'), findsOneWidget);

    final scopeCreated = auditingLogStore.entries
        .where((e) => e.name == 'scope_created')
        .where((e) => e.message.contains('route:/tickets/OB-PASS-QXX'))
        .toList();
    expect(scopeCreated, isNotEmpty);

    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));

    sessionTimeoutController.dispose();
  });
}
