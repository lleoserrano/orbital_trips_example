import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/auth/auth_session_controller.dart';
import 'package:orbital_trips_example/src/modules/auth/auth_module.dart';
import 'package:orbital_trips_example/src/modules/explore/explore_module.dart';
import 'package:orbital_trips_example/src/modules/explore/presentation/controller/explore_controller.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/entities/explore.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/repositories/explore_repository.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/usecases/explore_usecase.dart';
import 'package:orbital_trips_example/src/application/data/fixtures/fictitious_fixtures.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_shell_module.dart';
import 'package:orbital_trips_example/src/modules/trips/trips_module.dart';

import '../../../helpers/orbital_event_log.dart';
import '../../../helpers/test_router.dart';

void main() {
  test('R33 explore module opts into persistentScope', () {
    expect(exploreModule.persistentScope, isTrue);
  });

  test('R08 applyTags stores tags before explore success', () {
    final controller = ExploreController(
      useCase: ExploreUseCase(repository: _FakeExploreRepo()),
    );
    controller.emit(const ExploreLoading());
    controller.applyTags(['museum']);
    expect(controller.activeTags, ['museum']);
  });

  test('R08 ExploreController applyTags updates success filters', () {
    final controller = ExploreController(
      useCase: ExploreUseCase(repository: _FakeExploreRepo()),
    );
    controller.emit(
      ExploreSuccess(Explore(id: 'e', name: 'n', destinations: const [])),
    );
    controller.applyTags(['beach']);
    expect((controller.state as ExploreSuccess).activeTags, ['beach']);
  });

  test('R33 reload preserves applied tag filters', () async {
    final controller = ExploreController(
      useCase: ExploreUseCase(repository: _FakeExploreRepo()),
    );
    controller.emit(
      ExploreSuccess(
        Explore(id: 'e', name: 'n', destinations: const []),
        activeTags: const ['museum'],
      ),
    );
    controller.applyTags(const ['museum']);
    await controller.load();
    expect((controller.state as ExploreSuccess).activeTags, ['museum']);
  });

  testWidgets('R08 explore query tags from URI', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [exploreModule],
        initialUri: '/explore?tag=beach&tag=museum',
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.textContaining('Filters: beach, museum'), findsOneWidget);
  });

  testWidgets('R08 explore destination shows map fragment text', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [exploreModule],
        initialUri: '/explore/dest-qxn#map',
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump();
    expect(find.text('Map anchor (#map) is active.'), findsOneWidget);
  });

  testWidgets('R03 explore about navigation has no DI scope', (tester) async {
    final log = OrbitalEventLog();
    await tester.pumpWidget(
      testApp(
        modules: [exploreModule],
        initialUri: '/explore',
        restClient: FlakyRestClient(),
        logger: log.logger,
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    final scopesBefore = log.liveScopes.length;

    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();

    expect(log.liveScopes.length, scopesBefore);
    expect(
      log.events
          .where((e) => e.name == OrbitalLogEventName.scopeCreated)
          .map((e) => e.details['scopeName'] as String?),
      isNot(contains(contains('about'))),
    );
    expect(find.textContaining('no DI scope'), findsOneWidget);
  });

  testWidgets('R33 explore filters persist across tab switches', (
    tester,
  ) async {
    final restClient = FlakyRestClient();
    await tester.pumpWidget(
      testApp(
        modules: [authModule, tripsShellModule],
        initialUri: '/explore?tag=museum',
        session: AuthSessionController()..login(),
        restClient: restClient,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Filters: museum'), findsOneWidget);
    final controllerBefore = tester
        .element(find.text('Find your next stop'))
        .getOrbital<ExploreController>();

    await tester.tap(find.byTooltip('Trips'));
    await tester.pumpAndSettle();
    expect(find.text('Your trips'), findsOneWidget);

    await tester.tap(find.byTooltip('Explore'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Filters: museum'), findsOneWidget);
    final controllerAfter = tester
        .element(find.text('Find your next stop'))
        .getOrbital<ExploreController>();
    expect(identical(controllerBefore, controllerAfter), isTrue);
  });

  testWidgets('R33 leaving the explore module entirely keeps its module '
      'scope: same ExploreUseCase and tag filters on return', (tester) async {
    await tester.pumpWidget(
      testApp(
        modules: [tripsModule, exploreModule],
        initialUri: '/explore?tag=museum',
        restClient: FlakyRestClient(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Filters: museum'), findsOneWidget);
    final useCaseBefore = tester
        .element(find.text('Find your next stop'))
        .getOrbital<ExploreUseCase>();

    await testDelegate(tester).pushNamedAndRemoveAll('/trips');
    await tester.pumpAndSettle();
    expect(find.text('Your trips'), findsOneWidget);
    expect(
      find.text('Find your next stop', skipOffstage: false),
      findsNothing,
      reason: 'no explore page may remain on any stack',
    );

    await testDelegate(tester).pushNamed('/explore');
    await tester.pumpAndSettle();
    final useCaseAfter = tester
        .element(find.text('Find your next stop'))
        .getOrbital<ExploreUseCase>();
    expect(useCaseAfter, same(useCaseBefore));
    expect(find.textContaining('Filters: museum'), findsOneWidget);
  });

  testWidgets('R08 explore list opens destination with map fragment', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [exploreModule],
        initialUri: '/explore?tag=beach',
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.textContaining('Filters: beach'), findsOneWidget);
    await tapVisible(tester, find.text('Nova Arcadia'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Map anchor (#map) is active.'), findsOneWidget);
  });
  testWidgets('C12 explore module resolves WeatherService binding', (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        modules: [exploreModule],
        initialUri: '/explore',
        restClient: FlakyRestClient(),
      ),
    );
    await pumpRouteSettled(tester);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Find your next stop'), findsOneWidget);
  });
}

class _FakeExploreRepo implements ExploreRepository {
  @override
  Future<Explore> fetch() async => FictitiousFixtures.exploreSummary();
}
