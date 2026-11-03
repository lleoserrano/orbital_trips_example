import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/settings_page_factory.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/notification_preferences/notification_preferences_module.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/privacy/privacy_module.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/settings_module.dart';

import '../../../../helpers/production_trips_router.dart';
import '../../../../helpers/test_router.dart';

CupertinoPage<void> _latestCupertinoRoutePage(WidgetTester tester) {
  CupertinoPage<void>? latest;
  for (final nav in tester.widgetList<Navigator>(find.byType(Navigator))) {
    for (final page in nav.pages) {
      if (page is CupertinoPage<void>) {
        latest = page;
      }
    }
  }
  expect(
    latest,
    isA<CupertinoPage<void>>(),
    reason: 'R27 settings routes must push CupertinoPage instances',
  );
  return latest!;
}

void main() {
  test('R27 settings module uses Cupertino page factory for nested routes', () {
    expect(
      profileSettingsModule.pageFactory,
      same(settingsCupertinoPageFactory),
      reason: 'parent module owns the Cupertino factory',
    );
    expect(
      notificationPreferencesModule.pageFactory,
      isNull,
      reason: 'child inherits parent pageFactory',
    );
    expect(
      privacyModule.pageFactory,
      isNull,
      reason: 'child inherits parent pageFactory',
    );
  });

  test('R27 settingsCupertinoPageFactory builds CupertinoPage', () {
    final page = settingsCupertinoPageFactory(
      key: const ValueKey('settings'),
      child: const SizedBox.shrink(),
    );
    expect(page, isA<CupertinoPage<void>>());
  });

  testWidgets('R27 production router settings routes use CupertinoPage', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = await pumpProductionTripsRouter(
      tester,
      initialUri: Uri.parse('/profile/settings'),
    );
    final delegate = productionDelegate(router);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      _latestCupertinoRoutePage(tester),
      isA<CupertinoPage<void>>(),
      reason: 'R27 /profile/settings must use CupertinoPage',
    );

    await navigateAndSettle(
      tester,
      () => delegate.pushNamed('/profile/settings/privacy'),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      _latestCupertinoRoutePage(tester),
      isA<CupertinoPage<void>>(),
      reason: 'R27 /profile/settings/privacy must use CupertinoPage',
    );

    await navigateAndSettle(
      tester,
      () => delegate.pushNamed('/profile/settings/notification-preferences'),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      _latestCupertinoRoutePage(tester),
      isA<CupertinoPage<void>>(),
      reason:
          'R27 /profile/settings/notification-preferences must use CupertinoPage',
    );
  });
}
