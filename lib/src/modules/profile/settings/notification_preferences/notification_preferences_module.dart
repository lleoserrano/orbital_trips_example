import 'package:orbital/orbital.dart';

import '../../../../application/rest/rest_client.dart';
import 'data/repositories/notification_preferences_repository_impl.dart';
import 'domain/repositories/notification_preferences_repository.dart';
import 'domain/usecases/notification_preferences_usecase.dart';
import 'presentation/controller/notification_preferences_controller.dart';
import 'presentation/notification_preferences_page.dart';

final notificationPreferencesModule = OrbitalModule(
  path: '/notification-preferences',
  bindings: [
    OrbitalBinding.singleton<NotificationPreferencesController>(
      (i) => NotificationPreferencesController(
        useCase: i.get<NotificationPreferencesUseCase>(),
      ),
    ),
    OrbitalBinding.lazySingleton<NotificationPreferencesUseCase>(
      (i) => NotificationPreferencesUseCase(
        repo: i.get<NotificationPreferencesRepository>(),
      ),
    ),
    OrbitalBinding.lazySingleton<NotificationPreferencesRepository>(
      (i) => NotificationPreferencesRepositoryImpl(
        restClient: i.get<RestClient>(),
      ),
    ),
  ],
  routes: [OrbitalPageRoute(path: '/', builder: notificationPreferencesBuild)],
);
