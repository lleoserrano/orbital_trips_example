import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/widgets/global_async_loading_surface.dart';

void main() {
  testWidgets('global surface shows the Orbital Trips brand and destination', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GlobalAsyncLoadingSurface(
          state: OrbitalAsyncNavigationState(
            uri: Uri.parse('/explore'),
            background: const SizedBox.shrink(),
            hasAsyncBindings: true,
            hasAsyncMiddlewares: false,
            blocksPop: false,
          ),
        ),
      ),
    );

    expect(find.text('Orbital Trips'), findsOneWidget);
    expect(find.text('Loading /explore…'), findsOneWidget);
  });

  testWidgets('compact mode keeps the loading message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GlobalAsyncLoadingSurface(
          state: OrbitalAsyncNavigationState(
            uri: Uri.parse('/bookings'),
            background: const SizedBox.shrink(),
            hasAsyncBindings: false,
            hasAsyncMiddlewares: true,
            blocksPop: true,
          ),
          compact: true,
        ),
      ),
    );

    expect(find.text('Loading /bookings…'), findsOneWidget);
  });
}
