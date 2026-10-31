import 'package:orbital/orbital.dart';

import '../../application/auth/auth_session_controller.dart';
import '../../application/rest/rest_client.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/usecases/auth_usecase.dart';
import 'presentation/auth_page.dart';
import 'presentation/controller/auth_controller.dart';

final authModule = OrbitalModule(
  path: '/auth',
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<AuthController>(
          (i) => AuthController(useCase: i.get<AuthUseCase>()),
        ),
        OrbitalBinding.lazySingleton<AuthUseCase>(
          (i) => AuthUseCase(repository: i.get<AuthRepository>()),
        ),
        OrbitalBinding.lazySingleton<AuthRepository>(
          (i) => AuthRepositoryImpl(
            authSession: i.get<AuthSessionController>(),
            restClient: i.get<RestClient>(),
          ),
        ),
      ],
      builder: authBuild,
    ),
  ],
);
