part of 'notification_preferences_controller.dart';

sealed class NotificationPreferencesState {
  const NotificationPreferencesState();
}

final class NotificationPreferencesInitial
    extends NotificationPreferencesState {
  const NotificationPreferencesInitial();
}

final class NotificationPreferencesLoading
    extends NotificationPreferencesState {
  const NotificationPreferencesLoading();
}

final class NotificationPreferencesSuccess
    extends NotificationPreferencesState {
  const NotificationPreferencesSuccess(this.preferences);

  final NotificationPreferences preferences;
}

final class NotificationPreferencesError extends NotificationPreferencesState {
  const NotificationPreferencesError(this.message);

  final String message;
}
