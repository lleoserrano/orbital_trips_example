import 'package:orbital/orbital.dart';

import '../../../../application/rest/rest_client.dart';
import 'data/repositories/privacy_repository_impl.dart';
import 'domain/repositories/privacy_repository.dart';
import 'domain/usecases/privacy_usecase.dart';
import 'presentation/controller/privacy_controller.dart';
import 'presentation/privacy_page.dart';

final privacyModule = OrbitalModule(
  path: '/privacy',
  bindings: [
    OrbitalBinding.singleton<PrivacyController>(
      (i) => PrivacyController(useCase: i.get<PrivacyUseCase>()),
    ),
    OrbitalBinding.lazySingleton<PrivacyUseCase>(
      (i) => PrivacyUseCase(repository: i.get<PrivacyRepository>()),
    ),
    OrbitalBinding.lazySingleton<PrivacyRepository>(
      (i) => PrivacyRepositoryImpl(restClient: i.get<RestClient>()),
    ),
  ],
  routes: [OrbitalPageRoute(path: '/', builder: privacyBuild)],
);
