import 'app_config.dart';

/// Loads the [AppConfig] the splash waits for.
abstract interface class AppConfigRepository {
  Future<AppConfig> fetch();
}
