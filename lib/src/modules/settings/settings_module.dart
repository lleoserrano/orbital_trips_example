import 'package:orbital/orbital.dart';

import '../../application/widgets/settings_page_factory.dart';
import 'notification_preferences/notification_preferences_module.dart';
import 'presentation/settings_page.dart';
import 'privacy/privacy_module.dart';

/// Settings at path `/settings`, mounted under [profileModule] at
/// `/profile/settings` (orbital-bank mounts its settings module at app root;
/// this app keeps it under profile). Nested [OrbitalModuleRoute]s for
/// [notificationPreferencesModule] and [privacyModule] compose under
/// `/profile/settings/...` (R04).
final settingsModule = OrbitalModule(
  path: '/settings',
  pageFactory: settingsCupertinoPageFactory,
  routes: [
    OrbitalPageRoute(path: '/', builder: settingsBuild),
    OrbitalModuleRoute(module: notificationPreferencesModule),
    OrbitalModuleRoute(module: privacyModule),
  ],
);
