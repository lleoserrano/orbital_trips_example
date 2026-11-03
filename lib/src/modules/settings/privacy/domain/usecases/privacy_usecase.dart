import '../entities/privacy_log_settings.dart';
import '../repositories/privacy_repository.dart';

class PrivacyUseCase {
  PrivacyUseCase({required this._repository});

  final PrivacyRepository _repository;

  Future<PrivacyLogSettings> load() => _repository.load();

  Future<PrivacyLogSettings> save(PrivacyLogSettings settings) =>
      _repository.save(settings);
}
