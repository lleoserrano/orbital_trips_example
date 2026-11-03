import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'data/repositories/explore_repository_impl.dart';
import 'domain/repositories/explore_repository.dart';
import 'domain/services/weather_service.dart';
import 'domain/usecases/explore_usecase.dart';
import 'presentation/controller/explore_controller.dart';
import 'presentation/controller/explore_filters.dart';
import 'presentation/explore_page.dart';
import 'explore_offline_map_middleware.dart';

final exploreModule = OrbitalModule(
  path: '/explore',
  persistentScope: true,
  bindings: [
    OrbitalBinding.lazySingleton<ExploreRepository>(
      (i) => ExploreRepositoryImpl(restClient: i.get<RestClient>()),
    ),
    OrbitalBinding.lazySingleton<ExploreUseCase>(
      (i) => ExploreUseCase(repository: i.get<ExploreRepository>()),
    ),
    OrbitalBinding.lazySingleton<ExploreFilters>((_) => ExploreFilters()),
    OrbitalBinding.lazySingletonAsync<WeatherService>((i) async {
      await i.get<RestClient>().fakeRequest('/weather');
      return WeatherService();
    }),
  ],
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<ExploreController>(
          (i) => ExploreController(
            useCase: i.get<ExploreUseCase>(),
            filters: i.get<ExploreFilters>(),
          ),
        ),
      ],
      builder: exploreBuild,
    ),
    OrbitalPageRoute(
      path: '/about',
      createScope: false,
      builder: exploreAboutBuild,
    ),
    OrbitalPageRoute(
      path: '/offline-map',
      middlewares: [const ExploreOfflineMapMiddleware()],
      builder: exploreOfflineMapBuild,
    ),
    OrbitalPageRoute(path: '/:destinationId', builder: exploreDestinationBuild),
  ],
);
