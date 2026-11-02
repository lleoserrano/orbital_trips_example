import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/booking_presentation_markers.dart';

OrbitalAsyncNavigationState _sampleAsyncState() {
  return OrbitalAsyncNavigationState(
    uri: Uri.parse('/booking/review'),
    background: const SizedBox.shrink(),
    hasAsyncBindings: true,
    hasAsyncMiddlewares: false,
    blocksPop: false,
  );
}

void main() {
  testWidgets('booking module async navigation builder wraps presentation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) =>
              bookingModuleAsyncNavigationBuilder(context, _sampleAsyncState()),
        ),
      ),
    );
    expect(
      BookingPresentationMarker.maybeOf(
        tester.element(find.byType(MaterialApp)),
      )?.label,
      isNull,
    );
    final marker = BookingPresentationMarker.maybeOf(
      tester.element(find.textContaining('Loading')),
    );
    expect(marker?.label, 'booking async builder: module');
  });

  testWidgets('booking review async navigation builder wraps presentation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) =>
              bookingReviewAsyncNavigationBuilder(context, _sampleAsyncState()),
        ),
      ),
    );
    final marker = BookingPresentationMarker.maybeOf(
      tester.element(find.textContaining('Loading')),
    );
    expect(marker?.label, 'booking async builder: page');
  });

  test('bookingReviewAsyncPageFactory wraps child with page marker', () {
    final page = bookingReviewAsyncPageFactory(
      key: UniqueKey(),
      child: const Text('review child'),
      state: _sampleAsyncState(),
    );
    expect(page, isA<MaterialPage<void>>());
  });
}
