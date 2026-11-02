import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/widgets/global_async_loading_surface.dart';
import 'package:orbital_trips_example/src/modules/tickets/ticket_page_factory.dart';

const _asyncState = OrbitalAsyncNavigationState(
  uri: Uri.parse('/tickets/TK-LIS-TYO-0312'),
  background: SizedBox.shrink(),
  hasAsyncBindings: true,
  hasAsyncMiddlewares: false,
  blocksPop: true,
);

void main() {
  test('ticketSlideUpAsyncPageFactory builds a slide-up page', () {
    final page = ticketSlideUpAsyncPageFactory(
      key: const ValueKey('async-ticket'),
      child: const Text('boarding'),
      state: _asyncState,
    );
    expect(page, isA<Page<void>>());
  });

  testWidgets('ticketSlideUpAsyncNavigationBuilder shows loading surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) =>
              ticketSlideUpAsyncNavigationBuilder(context, _asyncState),
        ),
      ),
    );
    expect(find.byType(GlobalAsyncLoadingSurface), findsOneWidget);
  });
}
