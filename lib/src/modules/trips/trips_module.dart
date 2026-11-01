import 'package:orbital/orbital.dart';

import '../../application/rest/rest_client.dart';
import 'data/repositories/trips_repository_impl.dart';
import 'domain/entities/trips_usecase_marker.dart';
import 'domain/repositories/trips_repository.dart';
import 'domain/services/trip_currency_formatter.dart';
import 'domain/usecases/trips_usecase.dart';
import 'presentation/controller/itinerary_day_controller.dart';
import 'presentation/controller/trip_detail_controller.dart';
import 'presentation/controller/trips_list_controller.dart';
import 'presentation/itinerary_day_page.dart';
import 'presentation/new_trip_page.dart';
import 'presentation/trip_detail_page.dart';
import 'presentation/trips_page.dart';

final tripsModule = OrbitalModule(
  id: 'trips',
  path: '/trips',
  bindings: [
    OrbitalBinding.lazySingleton<TripsRepository>(
      (i) => TripsRepositoryImpl(restClient: i.get<RestClient>()),
    ),
    OrbitalBinding.lazySingleton<TripsUseCase>(
      (i) => TripsUseCase(repository: i.get<TripsRepository>()),
    ),
    OrbitalBinding.singleton<TripsUseCaseMarker>(
      (_) => const TripsUseCaseMarker(moduleLabel: 'Trips module'),
    ),
    OrbitalBinding.singleton<TripCurrencyFormatter>(
      (_) => EurTripCurrencyFormatter(),
      key: const OrbitalKey('EUR'),
    ),
    OrbitalBinding.singleton<TripCurrencyFormatter>(
      (_) => JpyTripCurrencyFormatter(),
      key: const OrbitalKey('JPY'),
    ),
    OrbitalBinding.singleton<TripsListController>(
      (i) => TripsListController(useCase: i.get<TripsUseCase>()),
    ),
  ],
  routes: [
    OrbitalPageRoute(path: '/', builder: tripsBuild),
    OrbitalPageRoute(path: '/new', builder: newTripBuild),
    OrbitalPageRoute(
      path: '/:tripId',
      persistentScope: true,
      persistentScopeKeyBuilder: (uri) => 'trip:${uri.pathSegments.last}',
      bindings: [
        OrbitalBinding.singleton<TripDetailController>(
          (i) => TripDetailController(
            useCase: i.get<TripsUseCase>(),
            eurFormatter: i.get<TripCurrencyFormatter>(
              key: const OrbitalKey('EUR'),
            ),
            jpyFormatter: i.get<TripCurrencyFormatter>(
              key: const OrbitalKey('JPY'),
            ),
          ),
        ),
      ],
      builder: tripDetailBuild,
    ),
    OrbitalPageRoute(
      path: '/:tripId/days/:dayIndex',
      bindings: [
        OrbitalBinding.singleton<ItineraryDayController>(
          (i) => ItineraryDayController(useCase: i.get<TripsUseCase>()),
        ),
      ],
      builder: itineraryDayBuild,
    ),
  ],
);
