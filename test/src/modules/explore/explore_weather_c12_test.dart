import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/data/fixtures/fictitious_fixtures.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/entities/explore.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/repositories/explore_repository.dart';
import 'package:orbital_trips_example/src/modules/explore/explore_module.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/services/weather_service.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/usecases/explore_usecase.dart';
import 'package:orbital_trips_example/src/modules/explore/presentation/controller/explore_controller.dart';
import 'package:orbital_trips_example/src/modules/explore/presentation/controller/explore_filters.dart';
import 'package:orbital_trips_example/src/modules/explore/presentation/explore_page.dart';

import '../../../helpers/orbital_scope_harness.dart';
import '../../../helpers/test_router.dart';

void main() {
  test(
    'C12 exploreModule WeatherService binding resolves via RestClient',
    () async {
      final scope = await createTestOrbitalScope(
        bindings: [
          OrbitalBinding.singleton<RestClient>((i) => FlakyRestClient()),
          ...exploreModule.bindings,
        ],
      );
      addTearDown(scope.dispose);
      final weather = await scope.getAsync<WeatherService>();
      expect(await weather.summaryFor('dest-qxn'), contains('dest-qxn'));
    },
  );

  testWidgets('C12 explore weather line when WeatherService is ready', (
    tester,
  ) async {
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<RestClient>((i) => FlakyRestClient()),
        OrbitalBinding.lazySingletonAsync<WeatherService>((i) async {
          await i.get<RestClient>().fakeRequest('/weather');
          return const WeatherService();
        }),
        OrbitalBinding.singleton<ExploreController>(
          (i) => ExploreController(
            useCase: ExploreUseCase(repository: _FakeExploreRepo()),
          ),
        ),
      ],
    );
    addTearDown(scope.dispose);
    await scope.getAsync<WeatherService>();
    scope.get<ExploreController>().emit(
      ExploreSuccess(
        Explore(
          id: 'e',
          name: 'Find your next stop',
          destinations: FictitiousFixtures.exploreSummary().destinations,
        ),
      ),
    );
    final routeContext = OrbitalRouteContext(
      uri: Uri.parse('/explore'),
      path: '/explore',
      pathParams: const {},
      queryParams: const {},
      queryParametersAll: const {},
      fragment: '',
      arguments: null,
      scope: scope,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: OrbitalScopeProvider(
            scope: scope,
            routeContext: routeContext,
            child: Builder(
              builder: (context) => exploreBuild(context, routeContext),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Sample weather'), findsOneWidget);
  });

  testWidgets('C12 explore shows warm-up line until WeatherService is ready', (
    tester,
  ) async {
    const summary = 'Sample weather for dest-qxn — mild and breezy.';
    final restClient = _PendingWeatherRestClient();
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<RestClient>((i) => restClient),
        ...exploreModule.bindings,
        OrbitalBinding.singleton<ExploreController>(
          (i) => ExploreController(
            useCase: i.get<ExploreUseCase>(),
            filters: i.get<ExploreFilters>(),
          ),
        ),
      ],
    );
    addTearDown(scope.dispose);
    final routeContext = OrbitalRouteContext(
      uri: Uri.parse('/explore'),
      path: '/explore',
      pathParams: const {},
      queryParams: const {},
      queryParametersAll: const {},
      fragment: '',
      arguments: null,
      scope: scope,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: OrbitalScopeProvider(
            scope: scope,
            routeContext: routeContext,
            child: Builder(
              builder: (context) => exploreBuild(context, routeContext),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Weather warms up…'), findsOneWidget);
    expect(find.text(summary), findsNothing);

    restClient.resolveWeather();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text(summary), findsOneWidget);
    expect(find.text('Weather warms up…'), findsNothing);
  });
}

class _PendingWeatherRestClient extends RestClient {
  final Completer<void> _weatherGate = Completer<void>();

  void resolveWeather() {
    if (!_weatherGate.isCompleted) {
      _weatherGate.complete();
    }
  }

  @override
  Future<void> fakeRequest(String url) async {
    if (url == '/weather') {
      await _weatherGate.future;
    }
  }
}

class _FakeExploreRepo implements ExploreRepository {
  @override
  Future<Explore> fetch() async => Explore(
    id: 'e',
    name: 'Find your next stop',
    destinations: FictitiousFixtures.exploreSummary().destinations,
  );
}
