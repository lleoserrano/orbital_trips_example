import '../entities/notification_preferences.dart';

abstract interface class NotificationPreferencesRepository {
  Future<NotificationPreferences> load();

  Future<NotificationPreferences> save(NotificationPreferences preferences);
}
