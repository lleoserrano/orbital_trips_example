import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'data/repositories/bookings_repository_impl.dart';
import 'domain/repositories/bookings_repository.dart';
import 'domain/usecases/bookings_usecase.dart';
import 'presentation/controller/bookings_controller.dart';
import 'presentation/bookings_page.dart';

final bookingsModule = OrbitalModule(
  path: '/bookings',
  routes: [
    OrbitalPageRoute(
      path: '/',
      bindings: [
        OrbitalBinding.singleton<BookingsController>(
          (i) => BookingsController(useCase: i.get<BookingsUseCase>()),
        ),
        OrbitalBinding.lazySingleton<BookingsUseCase>(
          (i) => BookingsUseCase(repository: i.get<BookingsRepository>()),
        ),
        OrbitalBinding.lazySingleton<BookingsRepository>(
          (i) => BookingsRepositoryImpl(restClient: i.get<RestClient>()),
        ),
      ],
      builder: bookingsBuild,
    ),
  ],
);
