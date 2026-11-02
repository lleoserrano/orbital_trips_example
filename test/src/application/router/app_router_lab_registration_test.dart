import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

void main() {
  Future<void> pumpProductionRouter(
    WidgetTester tester, {
    required bool includeLab,
    required Uri initialUri,
  }) async {
    authSessionController.login();
    addTearDown(authSessionController.logout);

    final router = AppRouter.buildTripsRouter(
      includeLab: includeLab,
      enableDevtoolsBridge: false,
      initialUri: initialUri,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pump();
    await tester.pumpAndSettle();
  }

  testWidgets('with includeLab false, /lab is not registered', (tester) async {
    await pumpProductionRouter(
      tester,
      includeLab: false,
      initialUri: Uri.parse('/lab'),
    );

    expect(find.text('Demo controls'), findsNothing);
    expect(find.text('Lost in transit'), findsOneWidget);
  });

  testWidgets('with includeLab false, orbitaltrips:///lab is not registered', (
    tester,
  ) async {
    await pumpProductionRouter(
      tester,
      includeLab: false,
      initialUri: AppRouter.resolveTripsInitialUri(
        platformRouteName: 'orbitaltrips:///lab',
      ),
    );

    expect(find.text('Demo controls'), findsNothing);
    expect(find.text('Lost in transit'), findsOneWidget);
  });

  testWidgets('with includeLab true, /lab shows Demo controls when signed in', (
    tester,
  ) async {
    await pumpProductionRouter(
      tester,
      includeLab: true,
      initialUri: Uri.parse('/lab'),
    );

    expect(find.text('Demo controls'), findsOneWidget);
    expect(find.text('Let membership expire (sample)'), findsOneWidget);
  });
}
