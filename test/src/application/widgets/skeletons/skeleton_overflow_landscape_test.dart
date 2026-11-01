import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_explore.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_itinerary_day.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_profile.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_trip_detail.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_trip_list.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/explore/explore_module.dart';
import 'package:orbital_trips_example/src/modules/profile/profile_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../../helpers/test_router.dart';

Future<void> pumpSized(
  WidgetTester tester,
  Widget child,
  Size size,
  TextScaler scaler,
) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final errors = <FlutterErrorDetails>[];
  final old = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = old);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: scaler,
        disableAnimations: true,
      ),
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
  await tester.pump();
  expect(tester.takeException(), isNull);
  expect(errors, isEmpty);
}

Future<void> pumpLoadedRoute(
  WidgetTester tester,
  Widget app,
  Size size,
  TextScaler scaler,
) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final errors = <FlutterErrorDetails>[];
  final old = FlutterError.onError;
  FlutterError.onError = errors.add;
  addTearDown(() => FlutterError.onError = old);
  await tester.pumpWidget(app);
  await pumpRouteSettled(tester);
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
  expect(tester.takeException(), isNull);
  expect(errors, isEmpty);
}

void main() {
  const portrait = Size(390, 844);
  const landscape = Size(844, 390);
  const scaler = TextScaler.linear(2);

  testWidgets('skeleton widgets avoid overflow portrait and landscape', (
    tester,
  ) async {
    for (final size in [portrait, landscape]) {
      for (final scale in [TextScaler.noScaling, scaler]) {
        await pumpSized(
          tester,
          const SizedBox(height: 500, child: SkeletonTripList()),
          size,
          scale,
        );
        await pumpSized(tester, const SkeletonTripDetail(), size, scale);
        await pumpSized(
          tester,
          const SizedBox(height: 400, child: SkeletonItineraryDay()),
          size,
          scale,
        );
        await pumpSized(
          tester,
          const SizedBox(height: 500, child: SkeletonExplore()),
          size,
          scale,
        );
        await pumpSized(
          tester,
          const SizedBox(height: 400, child: SkeletonProfile()),
          size,
          scale,
        );
      }
    }
  });

  testWidgets('loaded pages avoid overflow portrait and landscape', (
    tester,
  ) async {
    final session = AuthSessionController()..login();
    for (final size in [portrait, landscape]) {
      for (final scale in [TextScaler.noScaling, scaler]) {
        await pumpLoadedRoute(
          tester,
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: scale,
              disableAnimations: true,
            ),
            child: testApp(
              modules: [tripsModule],
              initialUri: '/trips',
              restClient: FlakyRestClient(),
            ),
          ),
          size,
          scale,
        );
        expect(find.text('Your trips'), findsOneWidget);

        await pumpLoadedRoute(
          tester,
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: scale,
              disableAnimations: true,
            ),
            child: testApp(
              modules: [authModule, tripsShellModule],
              initialUri: '/trips/lis-tyo-2027',
              session: session,
              restClient: FlakyRestClient(),
            ),
          ),
          size,
          scale,
        );
        expect(find.textContaining('Lisbon'), findsOneWidget);

        await pumpLoadedRoute(
          tester,
          MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: scale,
              disableAnimations: true,
            ),
            child: testApp(
              modules: [authModule, tripsShellModule],
              initialUri: '/trips/lis-tyo-2027/days/3',
              session: session,
              restClient: FlakyRestClient(),
            ),
          ),
          size,
          scale,
        );
        expect(find.text('Shibuya + Harajuku'), findsOneWidget);

        await pumpLoadedRoute(
          tester,
          testApp(
            modules: [exploreModule],
            initialUri: '/explore',
            restClient: FlakyRestClient(),
          ),
          size,
          scale,
        );
        expect(find.text('Find your next stop'), findsOneWidget);

        await pumpLoadedRoute(
          tester,
          testApp(
            modules: [exploreModule],
            initialUri: '/explore/dest-nva',
            restClient: FlakyRestClient(),
          ),
          size,
          scale,
        );
        expect(find.text('Destination id: dest-nva'), findsOneWidget);

        await pumpLoadedRoute(
          tester,
          testApp(
            modules: [exploreModule],
            initialUri: '/explore/about',
            restClient: FlakyRestClient(),
          ),
          size,
          scale,
        );
        expect(find.textContaining('no DI scope'), findsOneWidget);

        await pumpLoadedRoute(
          tester,
          testApp(
            modules: [profileModule],
            initialUri: '/profile',
            session: session,
            restClient: FlakyRestClient(),
          ),
          size,
          scale,
        );
        expect(find.text('Avery Voyager'), findsOneWidget);
      }
    }
  });
}
