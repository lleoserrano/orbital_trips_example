import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/app.dart';
import 'package:orbital_trips_example/src/application/navigation/root_navigation.dart';
import 'package:orbital_trips_example/src/application/router/app_router.dart';

import '../../../helpers/app_start.dart';

void main() {
  testWidgets('defaultRootNavigator uses the production host router', (
    tester,
  ) async {
    AppRouter.disposeTripsRouter();
    addTearDown(AppRouter.disposeTripsRouter);
    await tester.pumpWidget(const OrbitalTripsApp());
    await pumpPastSplash(tester);
    await defaultRootNavigator('/auth');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-email')), findsOneWidget);
  });
}
