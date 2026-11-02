import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_back_button_dispatcher.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_controller.dart';
import 'package:orbital_trips_example/src/application/ui/ui_blocker_overlay.dart';

import '../../../helpers/test_router.dart';

void main() {
  setUp(() {
    while (uiBlocker.blocked) {
      uiBlocker.hide();
    }
  });

  testWidgets(
    'Q19 AppRouter.buildTripsRouter wires the UI blocker back dispatcher',
    (tester) async {
      TestWidgetsFlutterBinding.ensureInitialized();

      tester.binding.platformDispatcher.defaultRouteNameTestValue = '/splash';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );

      final router = AppRouter.buildTripsRouter(enableDevtoolsBridge: false);
      addTearDown(router.dispose);

      expect(
        router.backButtonDispatcher,
        same(uiBlockerBackButtonDispatcher),
        reason:
            'buildTripsRouter must wire uiBlockerBackButtonDispatcher '
            'as backButtonDispatcher',
      );

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => Stack(
            children: [
              child!,
              UiBlockerOverlay(controller: uiBlocker),
            ],
          ),
        ),
      );
      await pumpRouteSettled(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Orbital Trips'), findsOneWidget);

      uiBlocker.show();
      await tester.pump();

      final wiredDispatcher =
          router.backButtonDispatcher as UiBlockerBackButtonDispatcher;

      expect(
        await wiredDispatcher.didPopRoute(),
        isTrue,
        reason:
            'didPopRoute on the wired dispatcher must report handled while blocked',
      );
      await tester.pump();
      expect(
        find.text('Orbital Trips'),
        findsOneWidget,
        reason: 'system back must not pop the route while UI blocker is active',
      );

      uiBlocker.hide();
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));
      await tester.pump();
    },
  );
}
