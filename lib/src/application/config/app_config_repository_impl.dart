import '../rest/rest_client.dart';
import 'app_config.dart';
import 'app_config_repository.dart';

/// Serves a fixed sample [AppConfig] after the [RestClient] latency hop.
class AppConfigRepositoryImpl implements AppConfigRepository {
  AppConfigRepositoryImpl({required this._restClient});

  final RestClient _restClient;

  @override
  Future<AppConfig> fetch() async {
    await _restClient.fakeRequest('/config');
    return const AppConfig(onboardingEnabled: true, channel: 'preview');
  }
}
