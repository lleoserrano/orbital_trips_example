import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/modules/lab/presentation/lab_mini_router_page.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('C25 C27 snapshot extension reports router_last_error', (
    tester,
  ) async {
    authSessionController.login();
    final router = AppRouter.buildTripsRouter(
      includeLab: true,
      initialUri: Uri.parse('/lab/redirect-loop'),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(OrbitalDebugBridge.isEnabled, isTrue);

    await tester.tap(find.text('Simulate loop'));
    await tester.pumpAndSettle();

    final info = await developer.Service.getInfo();
    expect(info, isNotNull);
    final snapshot = OrbitalDebugBridge.controller!.snapshot();
    final json = jsonDecode(snapshot.toJsonString()) as Map<String, Object?>;
    final health = json['health']! as Map<String, Object?>;
    final codes = [
      for (final issue in health['issues']! as List<Object?>)
        (issue! as Map<String, Object?>)['code'],
    ];
    expect(codes, contains('router_last_error'));
  });

  testWidgets('B01 R25 mini-router shows default loading, then the page', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LabMiniRouterPage(
          router: buildLabMiniRouter(
            rawLoadingDelay: const Duration(milliseconds: 600),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open raw loading'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      find.byWidgetPredicate((w) => w is PopScope && !w.canPop),
      findsWidgets,
    );
    await tester.pumpAndSettle();
    expect(find.text('Raw loading finished'), findsOneWidget);
  });
}
