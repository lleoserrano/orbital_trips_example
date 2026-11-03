import '../rest/rest_client.dart';
import '../../modules/splash/splash_startup_options.dart';
import 'app_config.dart';
import 'app_config_repository.dart';

/// Serves a fixed sample [AppConfig] after the [RestClient] latency hop.
class AppConfigRepositoryImpl implements AppConfigRepository {
  AppConfigRepositoryImpl({
    required RestClient restClient,
    SplashStartupOptions? startupOptions,
  }) : _restClient = restClient,
       _startupOptions = startupOptions ?? splashStartupOptions;

  final RestClient _restClient;
  final SplashStartupOptions _startupOptions;

  @override
  Future<AppConfig> fetch() async {
    await _restClient.fakeRequest('/config');
    if (_startupOptions.failStartup) {
      throw StateError('Startup configuration failed (sample).');
    }
    return const AppConfig(onboardingEnabled: true, channel: 'preview');
  }
}
