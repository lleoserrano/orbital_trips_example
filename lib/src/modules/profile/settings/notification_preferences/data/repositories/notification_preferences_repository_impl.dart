import '../../../../../../application/rest/rest_client.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/notification_preferences_repository.dart';

class NotificationPreferencesRepositoryImpl
    implements NotificationPreferencesRepository {
  NotificationPreferencesRepositoryImpl({required RestClient restClient})
    : _restClient = restClient;

  final RestClient _restClient;
  NotificationPreferences _cache = const NotificationPreferences(
    tripReminders: true,
    exploreHighlights: false,
  );

  @override
  Future<NotificationPreferences> load() async {
    await _restClient.fakeRequest('/settings/notifications');
    return _cache;
  }

  @override
  Future<NotificationPreferences> save(
    NotificationPreferences preferences,
  ) async {
    await _restClient.fakeRequest('/settings/notifications');
    _cache = preferences;
    return _cache;
  }
}
