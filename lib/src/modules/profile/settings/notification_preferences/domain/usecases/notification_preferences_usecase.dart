import '../entities/notification_preferences.dart';
import '../repositories/notification_preferences_repository.dart';

class NotificationPreferencesUseCase {
  NotificationPreferencesUseCase({
    required NotificationPreferencesRepository repo,
  }) : _repo = repo;

  final NotificationPreferencesRepository _repo;

  Future<NotificationPreferences> load() => _repo.load();

  Future<NotificationPreferences> save(NotificationPreferences preferences) =>
      _repo.save(preferences);
}
