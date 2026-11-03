import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/widgets/settings_page_factory.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/notification_preferences/notification_preferences_module.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/privacy/privacy_module.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/settings_module.dart';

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
    expect(page.runtimeType.toString(), contains('CupertinoPage'));
  });
}
