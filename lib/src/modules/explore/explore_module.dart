import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'data/repositories/explore_repository_impl.dart';
import 'domain/repositories/explore_repository.dart';
import 'domain/usecases/explore_usecase.dart';
import 'presentation/controller/explore_controller.dart';
import 'presentation/explore_page.dart';

final exploreModule = OrbitalModule(
  path: '/explore',
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<ExploreController>(
          (i) => ExploreController(useCase: i.get<ExploreUseCase>()),
        ),
        OrbitalBinding.lazySingleton<ExploreUseCase>(
          (i) => ExploreUseCase(repository: i.get<ExploreRepository>()),
        ),
        OrbitalBinding.lazySingleton<ExploreRepository>(
          (i) => ExploreRepositoryImpl(restClient: i.get<RestClient>()),
        ),
      ],
      builder: exploreBuild,
    ),
  ],
);
