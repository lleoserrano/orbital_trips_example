import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/navigation/app_exit_coordinator.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/trips/presentation/widgets/trips_floating_nav_bar.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../helpers/production_trips_router.dart';
import '../../../helpers/test_router.dart';

const _exitTitle = 'Exit Orbital Trips?';

/// Records `SystemNavigator.setFrameworkHandlesBack` calls. WidgetsApp only
/// forwards the handshake while the app is resumed.
List<bool> _recordBackHandshakes(WidgetTester tester) {
  final handshakes = <bool>[];
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
        handshakes.add(call.arguments as bool);
      }
      return null;
    },
  );
  addTearDown(() {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.detached);
  });
  return handshakes;
}

Future<void> _pumpSignedInTrips(
  WidgetTester tester, {
  bool Function()? canHandlePopRoute,
}) async {
  await tester.pumpWidget(
    testApp(
      modules: [authModule, tripsShellModule],
      initialUri: '/trips',
      session: AuthSessionController()..login(),
      restClient: FlakyRestClient(),
      canHandlePopRoute: canHandlePopRoute,
    ),
  );
  await pumpRouteSettled(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
}

/// Starts a system back without awaiting it (guarded navigations only finish
/// once frames are pumped), then pumps until the transition settles.
Future<void> _systemBack(WidgetTester tester, OrbitalRouter router) async {
  unawaited(
    router.backButtonDispatcher.invokeCallback(Future<bool>.value(false)),
  );
  await tester.pump();
  await tester.pumpAndSettle();
}

/// Delivers a platform deep link to the running app.
Future<void> _deepLink(
  WidgetTester tester,
  OrbitalRouter router,
  String uri,
) async {
  unawaited(router.routerDelegate.setNewRoutePath(Uri.parse(uri)));
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('X01 ORB-26 tab switch re-reports Android predictive back', (
    tester,
  ) async {
    final handshakes = _recordBackHandshakes(tester);
    await _pumpSignedInTrips(tester);
    handshakes.clear();

    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    expect(handshakes, isNotEmpty);
    expect(handshakes.last, isTrue);

    final allowed = await tester.binding.handlePopRoute();
    expect(allowed, isTrue);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TripsFloatingNavBar>(find.byType(TripsFloatingNavBar))
          .activeIndex,
      0,
    );
    expect(find.text('Your trips'), findsOneWidget);
  });

  testWidgets(
    'X01 P-4 canHandlePopRoute false at initialUri lets Android handle back',
    (tester) async {
      final handshakes = _recordBackHandshakes(tester);
      await _pumpSignedInTrips(tester, canHandlePopRoute: () => false);

      expect(testDelegate(tester).engine.canHandleSystemBack, isFalse);
      expect(handshakes, isNotEmpty);
      expect(handshakes.last, isFalse);
    },
  );

  testWidgets(
    'X01 P-4 canHandlePopRoute true at initialUri claims back for the exit '
    'dialog',
    (tester) async {
      final handshakes = _recordBackHandshakes(tester);
      await _pumpSignedInTrips(tester, canHandlePopRoute: () => true);

      expect(testDelegate(tester).engine.canHandleSystemBack, isTrue);
      expect(handshakes, isNotEmpty);
      expect(handshakes.last, isTrue);

      unawaited(tester.binding.handlePopRoute());
      await tester.pumpAndSettle();
      expect(find.text(_exitTitle), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text(_exitTitle), findsNothing);
      expect(find.text('Your trips'), findsOneWidget);
    },
  );

  testWidgets(
    'X01 P-4 exit confirmation off: the coordinator declines back without a '
    'dialog',
    (tester) async {
      final navigatorKey = GlobalKey<NavigatorState>();
      var exited = false;
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          home: const Scaffold(body: SizedBox()),
        ),
      );
      final coordinator = AppExitCoordinator(
        navigatorKey: navigatorKey,
        onExit: () async => exited = true,
        confirmExit: () => false,
      );

      expect(coordinator.canHandleRootPop(), isFalse);
      final handled = coordinator.handleRootPop();
      await tester.pumpAndSettle();
      expect(find.text(_exitTitle), findsNothing);
      expect(await handled, isFalse);
      expect(exited, isFalse);
    },
  );

  testWidgets(
    'X01 P-4 production router forwards canHandlePopRoute to the handshake',
    (tester) async {
      final handshakes = _recordBackHandshakes(tester);
      final router = await pumpProductionTripsRouter(
        tester,
        initialUri: Uri.parse('/trips'),
        canHandlePopRoute: () => false,
      );

      expect(productionDelegate(router).engine.canHandleSystemBack, isFalse);
      expect(handshakes, isNotEmpty);
      expect(handshakes.last, isFalse);
    },
  );

  group('X02 ORB-6 BUG-2 deep-link back climbs routed ancestors', () {
    // Sets debugDefaultTargetPlatformOverride to Android and restores it in
    // the variant tear-down, before flutter_test verifies debug variables.
    final android = TargetPlatformVariant.only(TargetPlatform.android);

    testWidgets(
      'X02 branch deep link to a ticket climbs to the booking, then the '
      'bookings list, without the exit dialog',
      (tester) async {
        final router = await pumpProductionTripsRouter(
          tester,
          initialUri: Uri.parse('/trips'),
        );
        final delegate = productionDelegate(router);
        expect(find.text('Your trips'), findsOneWidget);

        await _deepLink(tester, router, '/bookings/OB-QXN-QXM-1104/ticket');
        expect(find.text('Ticket OB-QXN-QXM-1104'), findsOneWidget);

        await _systemBack(tester, router);
        expect(find.text(_exitTitle), findsNothing);
        expect(
          delegate.currentConfiguration,
          Uri.parse('/bookings/OB-QXN-QXM-1104'),
        );
        expect(find.text('Booking issued'), findsOneWidget);

        await _systemBack(tester, router);
        expect(find.text(_exitTitle), findsNothing);
        expect(delegate.currentConfiguration, Uri.parse('/bookings'));
        expect(find.text('Your bookings'), findsOneWidget);
      },
      variant: android,
    );

    testWidgets(
      'X02 root-level deep link climbs to /lab and back toward initialUri; '
      'only initialUri shows the exit dialog',
      (tester) async {
        final router = await pumpProductionTripsRouter(
          tester,
          initialUri: Uri.parse('/trips'),
          includeLab: true,
        );
        final delegate = productionDelegate(router);

        await _deepLink(tester, router, '/lab/router-state');
        expect(find.text('Router state'), findsOneWidget);

        await _systemBack(tester, router);
        expect(find.text(_exitTitle), findsNothing);
        expect(delegate.currentConfiguration, Uri.parse('/lab'));
        expect(find.text('Lab'), findsOneWidget);

        await _systemBack(tester, router);
        expect(find.text(_exitTitle), findsNothing);
        expect(delegate.currentConfiguration, Uri.parse('/trips'));
        expect(find.text('Your trips'), findsOneWidget);

        await _systemBack(tester, router);
        expect(find.text(_exitTitle), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text(_exitTitle), findsNothing);
        expect(delegate.currentConfiguration, Uri.parse('/trips'));
      },
      variant: android,
    );
  });
}
