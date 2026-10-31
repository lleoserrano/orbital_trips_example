import 'package:orbital/orbital.dart';

import '../auth/app_shell_controller.dart';
import '../auth/auth_session_controller.dart';
import '../rest/rest_client.dart';

/// Bindings available to every module in the app.
final List<OrbitalBinding> appBindings = [
  OrbitalBinding.singleton<RestClient>((i) => RestClient()),
  OrbitalBinding.singleton<AuthSessionController>((i) => authSessionController),
  OrbitalBinding.singleton<AppShellController>((i) => appShellController),
];
