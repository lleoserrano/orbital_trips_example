import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/app.dart';

/// Delivers a platform deep link the way Android does on a warm start
/// (pushRouteInformation on flutter/navigation).
Future<void> _platformLink(WidgetTester tester, String location) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(
      MethodCall('pushRouteInformation', <String, dynamic>{
        'location': location,
        'state': null,
      }),
    ),
    (_) {},
  );
}

/// Fixed-duration pumps: the production app keeps a continuous animation, so
/// pumpAndSettle never settles.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

Future<void> _systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await _settle(tester);
}

Future<void> _login(WidgetTester tester) async {
  final fields = find.byType(EditableText);
  expect(fields, findsNWidgets(2), reason: 'X02a: sign-in form is shown');
  await tester.enterText(fields.at(0), 'qa.luci@example.com');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.text('Sign in').last);
  await _settle(tester);
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  testWidgets(
    'X02a warm ticket link after Bookings was opened by a cold deep link '
    'shows the ticket',
    (tester) async {
      tester.binding.platformDispatcher.defaultRouteNameTestValue =
          'orbitaltrips:///bookings';
      addTearDown(
        tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
      );
      await tester.pumpWidget(const OrbitalTripsApp());
      await _settle(tester);
      await _login(tester);
      expect(
        find.text('Your bookings'),
        findsOneWidget,
        reason: 'X02a: cold deep link /bookings lands on the bookings list',
      );

      await _systemBack(tester);
      expect(
        find.text('Your trips'),
        findsOneWidget,
        reason:
            'X02a: back from the deep-linked bookings list returns to Trips',
      );

      await _platformLink(
        tester,
        'orbitaltrips:///bookings/OB-QXN-QXM-1104/ticket',
      );
      await _settle(tester);
      expect(
        find.text('Ticket OB-QXN-QXM-1104'),
        findsOneWidget,
        reason:
            'X02a: the warm ticket deep link must paint the ticket, not the '
            'retained bookings list',
      );
      expect(find.text('Your bookings'), findsNothing);

      await _systemBack(tester);
      expect(
        find.text('Booking issued'),
        findsOneWidget,
        reason: 'X02a: back from the deep-linked ticket climbs to the booking',
      );
    },
    variant: android,
  );

  testWidgets(
    'X02a control: warm ticket link without a previous Bookings visit shows '
    'the ticket',
    (tester) async {
      await tester.pumpWidget(const OrbitalTripsApp());
      await _settle(tester);
      if (find.text('Get started').evaluate().isNotEmpty) {
        await tester.tap(find.text('Get started'));
        await _settle(tester);
      }
      await _login(tester);
      expect(find.text('Your trips'), findsOneWidget);

      await _platformLink(
        tester,
        'orbitaltrips:///bookings/OB-QXN-QXM-1104/ticket',
      );
      await _settle(tester);
      expect(
        find.text('Ticket OB-QXN-QXM-1104'),
        findsOneWidget,
        reason: 'X02a control: warm ticket deep link paints the ticket',
      );
    },
    variant: android,
  );
}
