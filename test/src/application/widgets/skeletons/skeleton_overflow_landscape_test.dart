import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_explore.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_itinerary_day.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_profile.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_trip_detail.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_trip_list.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/premium/premium_module.dart';
import 'package:orbital_trips_example/src/modules/premium/presentation/controller/membership_controller.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_vault.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';

import '../../../modules/booking/booking_wizard_test_helpers.dart';
import '../../../../helpers/test_router.dart';

const _portrait = Size(390, 844);
const _landscape = Size(844, 390);
const _views = [
  (_portrait, 1.0),
  (_portrait, 2.0),
  (_landscape, 1.0),
  (_landscape, 2.0),
];
const _timeout = Timeout(Duration(seconds: 30));

String _describe(Size size, double textScale) =>
    '${size.width.toInt()}x${size.height.toInt()} at ${textScale}x text';

/// Makes the test view [size] logical pixels with the system text size at
/// [textScale], the way a device reports them, and resets both afterwards.
void _useView(WidgetTester tester, Size size, double textScale) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Fails unless the widget at [finder] really sees [size] and [textScale].
void _expectSeesView(
  WidgetTester tester,
  Finder finder,
  Size size,
  double textScale,
) {
  final data = MediaQuery.of(tester.element(finder.first));
  expect(data.size, size, reason: 'page must see the test view size');
  expect(
    data.textScaler.scale(14),
    14 * textScale,
    reason: 'page must see the system text scale',
  );
}

/// Runs [body] and returns the layout errors (overflows, unbounded
/// constraints) it reported; every other error still fails the test.
///
/// The handler is restored in `finally`, not in a tear-down: flutter_test
/// checks `FlutterError.onError` and routes a failed `expect` through it
/// before tear-downs run, so a handler still overridden at that point turns
/// any failure into a hang until the test times out.
Future<List<String>> _layoutErrors(Future<void> Function() body) async {
  final errors = <String>[];
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.library == 'rendering library') {
      errors.add(details.exceptionAsString());
    } else {
      original?.call(details);
    }
  };
  try {
    await body();
  } finally {
    FlutterError.onError = original;
  }
  return errors;
}

/// A phone screen around [body]: app bar on top, navigation bar below.
Widget _framed(Widget body) => MaterialApp(
  home: Scaffold(
    appBar: AppBar(title: const Text('Trips')),
    body: body,
    bottomNavigationBar: NavigationBar(
      destinations: const [
        NavigationDestination(icon: Icon(Icons.luggage), label: 'Trips'),
        NavigationDestination(icon: Icon(Icons.explore), label: 'Explore'),
        NavigationDestination(icon: Icon(Icons.book), label: 'Bookings'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
      ],
    ),
  ),
);

/// Text that fits its 100px box at 1x (4 lines of 20px) and overflows it
/// at 2x: proves the system text scale reaches pages built by [testApp].
final _textScaleProbeModule = OrbitalModule(
  path: '/probe',
  routes: [
    OrbitalPageRoute(
      path: '/',
      builder: (context, routeContext) => const Scaffold(
        body: SizedBox(
          height: 100,
          child: Column(
            children: [
              Text('Probe line'),
              Text('Probe line'),
              Text('Probe line'),
              Text('Probe line'),
            ],
          ),
        ),
      ),
    ),
  ],
);

void main() {
  for (final (size, textScale) in _views) {
    final view = _describe(size, textScale);

    testWidgets(
      'skeletons fit an app bar + navigation bar frame, $view',
      timeout: _timeout,
      (tester) async {
        _useView(tester, size, textScale);
        for (final skeleton in const <Widget>[
          SkeletonTripList(),
          SkeletonTripDetail(),
          SkeletonItineraryDay(),
          SkeletonExplore(),
          SkeletonProfile(),
        ]) {
          final errors = await _layoutErrors(() async {
            await tester.pumpWidget(_framed(skeleton));
            await tester.pump();
          });
          expect(errors, isEmpty, reason: '${skeleton.runtimeType} at $view');
          _expectSeesView(
            tester,
            find.byType(skeleton.runtimeType),
            size,
            textScale,
          );
        }
      },
    );

    testWidgets(
      'F2 pages fit in the signed-in shell while loading and once '
      'loaded, $view',
      timeout: _timeout,
      (tester) async {
        _useView(tester, size, textScale);
        for (final (uri, skeleton, loaded) in [
          ('/trips', SkeletonTripList, find.text('Your trips')),
          ('/trips/qxx-qxm-2027', SkeletonTripDetail, find.text('Visits: 1')),
          (
            '/trips/qxx-qxm-2027/days/3',
            SkeletonItineraryDay,
            find.text('Brannick + Tolvane'),
          ),
          ('/explore', SkeletonExplore, find.text('Find your next stop')),
          ('/explore/dest-qxn', null, find.text('Destination id: dest-qxn')),
          ('/explore/about', null, find.textContaining('no DI scope')),
          ('/profile', SkeletonProfile, find.text('Avery Voyager')),
        ]) {
          final errors = await _layoutErrors(() async {
            await tester.pumpWidget(
              testApp(
                modules: [authModule, tripsShellModule],
                initialUri: uri,
                session: AuthSessionController()..login(),
                restClient: RestClient(),
              ),
            );
            await pumpRouteSettled(tester);
            if (skeleton != null) {
              expect(find.byType(skeleton), findsOneWidget, reason: uri);
              _expectSeesView(tester, find.byType(skeleton), size, textScale);
            }
            await tester.pump(const Duration(seconds: 2));
            await tester.pump();
            expect(loaded, findsOneWidget, reason: uri);
            _expectSeesView(tester, loaded, size, textScale);
          });
          expect(errors, isEmpty, reason: '$uri at $view');
        }
      },
    );
  }

  testWidgets(
    'negative control: a fixed tall Column in the same frame is '
    'reported as an overflow',
    timeout: _timeout,
    (tester) async {
      _useView(tester, _portrait, 1);
      final errors = await _layoutErrors(() async {
        // Full-width rows: a zero-width Column never paints, so Flutter
        // would not report its overflow at all.
        await tester.pumpWidget(
          _framed(
            Column(
              children: [
                for (var row = 0; row < 30; row++)
                  ListTile(title: Text('Fixed row $row')),
              ],
            ),
          ),
        );
        await tester.pump();
      });
      expect(errors, [contains('A RenderFlex overflowed by')]);
    },
  );

  for (final (textScale, overflows) in [(1.0, false), (2.0, true)]) {
    testWidgets(
      'negative control: text that fits at 1x overflows at 2x under '
      'testApp, ${textScale}x',
      timeout: _timeout,
      (tester) async {
        _useView(tester, _portrait, textScale);
        final errors = await _layoutErrors(() async {
          await tester.pumpWidget(
            testApp(modules: [_textScaleProbeModule], initialUri: '/probe'),
          );
          await tester.pumpAndSettle();
        });
        _expectSeesView(tester, find.text('Probe line'), _portrait, textScale);
        expect(
          errors,
          overflows ? [contains('A RenderFlex overflowed by')] : isEmpty,
        );
      },
    );
  }

  for (final (size, textScale) in _views) {
    final view = _describe(size, textScale);
    testWidgets('F3 booking wizard pages fit the signed-in shell, $view', (
      tester,
    ) async {
      _useView(tester, size, textScale);
      final errors = await _layoutErrors(() async {
        await tester.pumpWidget(
          testApp(
            modules: [authModule, tripsShellModule, bookingModule],
            initialUri: '/trips/qxx-qxm-2027',
            session: AuthSessionController()..login(),
            restClient: RestClient(),
          ),
        );
        await pumpRouteSettled(tester);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
        await startBookingWizard(tester);
        await fillBookingFlightStep(tester);
      });
      expect(errors, isEmpty, reason: view);
    });

    testWidgets('F3 booking issued page fits the signed-in shell, $view', (
      tester,
    ) async {
      _useView(tester, size, textScale);
      final errors = await _layoutErrors(() async {
        await tester.pumpWidget(
          testApp(
            modules: [authModule, tripsShellModule],
            initialUri: '/bookings/OB-QXN-QXM-1104',
            session: AuthSessionController()..login(),
            restClient: RestClient(),
          ),
        );
        await pumpRouteSettled(tester);
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
      });
      expect(errors, isEmpty, reason: view);
      _expectSeesView(tester, find.text('QXN → QXM'), size, textScale);
    });

    testWidgets('F4 boarding pass page fits the signed-in shell, $view', (
      tester,
    ) async {
      _useView(tester, size, textScale);
      final errors = await _layoutErrors(() async {
        await tester.pumpWidget(
          testApp(
            modules: [authModule, tripsShellModule, ticketsModule],
            initialUri:
                '/tickets/OB-PASS-QXX-QXN-0312?token=${TicketVaultImpl.sampleDeepLinkToken}',
            session: AuthSessionController()..login(),
            restClient: RestClient(),
          ),
        );
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
      });
      expect(errors, isEmpty, reason: view);
      _expectSeesView(tester, find.text('QR payload'), size, textScale);
      await leaveTicketRoute(tester);
    });

    testWidgets('F4 premium lounges page fits the signed-in shell, $view', (
      tester,
    ) async {
      _useView(tester, size, textScale);
      final membership = MembershipController();
      final errors = await _layoutErrors(() async {
        await tester.pumpWidget(
          testApp(
            modules: [authModule, tripsShellModule, premiumModule],
            initialUri: '/premium/upsell',
            session: AuthSessionController()..login(),
            membership: membership,
            restClient: RestClient(),
          ),
        );
        await pumpRouteSettled(tester);
        await tester.pump(const Duration(seconds: 2));
        membership.enrollOrbitalPlus();
        await testDelegate(tester).pushUri(Uri.parse('/premium/lounges'));
        await tester.pumpAndSettle();
      });
      expect(errors, isEmpty, reason: view);
      _expectSeesView(tester, find.text('Plan: Orbital+'), size, textScale);
    });

    testWidgets('F4 lounge detail page fits the signed-in shell, $view', (
      tester,
    ) async {
      _useView(tester, size, textScale);
      final membership = MembershipController();
      final errors = await _layoutErrors(() async {
        await tester.pumpWidget(
          testApp(
            modules: [authModule, tripsShellModule, premiumModule],
            initialUri: '/premium/upsell',
            session: AuthSessionController()..login(),
            membership: membership,
            restClient: RestClient(),
          ),
        );
        await pumpRouteSettled(tester);
        await tester.pump(const Duration(seconds: 2));
        membership.enrollOrbitalPlus();
        await testDelegate(
          tester,
        ).pushUri(Uri.parse('/premium/lounges/qxn-harbor'));
        await tester.pumpAndSettle();
      });
      expect(errors, isEmpty, reason: view);
      _expectSeesView(
        tester,
        find.textContaining('Sample lounge amenities'),
        size,
        textScale,
      );
    });

    testWidgets('F4 premium upsell page fits the signed-in shell, $view', (
      tester,
    ) async {
      _useView(tester, size, textScale);
      final errors = await _layoutErrors(() async {
        await tester.pumpWidget(
          testApp(
            modules: [authModule, tripsShellModule, premiumModule],
            initialUri: '/premium/upsell',
            session: AuthSessionController()..login(),
            restClient: RestClient(),
          ),
        );
        await pumpRouteSettled(tester);
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
      });
      expect(errors, isEmpty, reason: view);
      _expectSeesView(
        tester,
        find.text('Join Orbital+ (sample)'),
        size,
        textScale,
      );
    });
  }
}
