import '../entities/privacy_log_settings.dart';

abstract interface class PrivacyRepository {
  Future<PrivacyLogSettings> load();

  Future<PrivacyLogSettings> save(PrivacyLogSettings settings);
}
