import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'data/repositories/trips_repository_impl.dart';
import 'domain/repositories/trips_repository.dart';
import 'domain/usecases/trips_usecase.dart';
import 'presentation/controller/trips_controller.dart';
import 'presentation/trips_page.dart';

final tripsModule = OrbitalModule(
  path: '/trips',
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<TripsController>(
          (i) => TripsController(useCase: i.get<TripsUseCase>()),
        ),
        OrbitalBinding.lazySingleton<TripsUseCase>(
          (i) => TripsUseCase(repository: i.get<TripsRepository>()),
        ),
        OrbitalBinding.lazySingleton<TripsRepository>(
          (i) => TripsRepositoryImpl(restClient: i.get<RestClient>()),
        ),
      ],
      builder: tripsBuild,
    ),
  ],
);
