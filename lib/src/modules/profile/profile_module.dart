import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'domain/repositories/profile_repository.dart';
import 'domain/usecases/profile_usecase.dart';
import 'presentation/controller/profile_controller.dart';
import 'presentation/profile_page.dart';
import '../settings/settings_module.dart';

final profileModule = OrbitalModule(
  path: '/profile',
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<ProfileController>(
          (i) => ProfileController(useCase: i.get<ProfileUseCase>()),
        ),
        OrbitalBinding.lazySingleton<ProfileUseCase>(
          (i) => ProfileUseCase(repository: i.get<ProfileRepository>()),
        ),
        OrbitalBinding.lazySingleton<ProfileRepository>(
          (i) => ProfileRepositoryImpl(restClient: i.get<RestClient>()),
        ),
      ],
      builder: profileBuild,
    ),
    OrbitalModuleRoute(module: profileSettingsModule),
  ],
);
