import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/navigation/app_exit_coordinator.dart';

void main() {
  testWidgets(
    'R32 AppExitCoordinator default onExit calls SystemNavigator.pop',
    (tester) async {
      var systemPopCalled = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'SystemNavigator.pop') {
              systemPopCalled = true;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null),
      );

      final navigatorKey = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: SizedBox()),
        ),
      );

      final coordinator = AppExitCoordinator(navigatorKey: navigatorKey);
      final popFuture = coordinator.handleRootPop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Exit'));
      await tester.pumpAndSettle();
      await popFuture;

      expect(systemPopCalled, isTrue, reason: 'default exit must pop the app');
    },
  );

  testWidgets(
    'R32 AppExitCoordinator returns false without navigator context',
    (tester) async {
      final coordinator = AppExitCoordinator(
        navigatorKey: GlobalKey<NavigatorState>(),
      );
      expect(await coordinator.handleRootPop(), isFalse);
    },
  );
}
