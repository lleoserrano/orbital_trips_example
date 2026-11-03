import 'package:orbital/orbital.dart';

import '../auth/app_shell_controller.dart';
import '../auth/auth_session_controller.dart';
import '../config/app_config_repository.dart';
import '../config/app_config_repository_impl.dart';
import '../rest/rest_client.dart';
import '../navigation/root_navigation.dart';
import '../session/session_timeout_controller.dart';
import '../../modules/premium/presentation/controller/membership_controller.dart';
import '../../modules/splash/splash_startup_options.dart';

/// Bindings available to every module in the app.
final List<OrbitalBinding> appBindings = [
  OrbitalBinding.singleton<RestClient>((i) => RestClient()),
  OrbitalBinding.singleton<AuthSessionController>((i) => authSessionController),
  OrbitalBinding.singleton<AppShellController>((i) => appShellController),
  OrbitalBinding.singleton<SessionTimeoutController>(
    (i) => sessionTimeoutController,
  ),
  OrbitalBinding.singleton<SplashStartupOptions>((_) => SplashStartupOptions()),
  OrbitalBinding.lazySingleton<AppConfigRepository>(
    (i) => AppConfigRepositoryImpl(
      restClient: i.get<RestClient>(),
      startupOptions: i.get<SplashStartupOptions>(),
    ),
  ),
  OrbitalBinding.singleton<MembershipController>((_) => MembershipController()),
  OrbitalBinding.singleton<RootNavigator>((_) => defaultRootNavigator),
];
