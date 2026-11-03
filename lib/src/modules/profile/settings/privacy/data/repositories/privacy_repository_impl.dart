import 'package:orbital/orbital.dart';

import '../../../../../../application/logging/app_logging.dart';
import '../../../../../../application/rest/rest_client.dart';
import '../../domain/entities/privacy_log_settings.dart';
import '../../domain/repositories/privacy_repository.dart';

class PrivacyRepositoryImpl implements PrivacyRepository {
  PrivacyRepositoryImpl({required RestClient restClient, OrbitalLogger? logger})
    : _restClient = restClient,
      _logger = logger ?? tripsLogger;

  final RestClient _restClient;
  final OrbitalLogger _logger;
  PrivacyLogSettings _cache = PrivacyLogSettings.fromLoggerConfig(
    tripsLogger.config,
  );

  @override
  Future<PrivacyLogSettings> load() async {
    await _restClient.fakeRequest('/settings/privacy');
    return _cache;
  }

  @override
  Future<PrivacyLogSettings> save(PrivacyLogSettings settings) async {
    await _restClient.fakeRequest('/settings/privacy');
    _cache = settings;
    _logger.reconfigure(config: settings.toLoggerConfig(colored: false));
    return _cache;
  }
}
