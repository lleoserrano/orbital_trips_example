import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/profile/domain/entities/premium_perks.dart';
import 'package:orbital_trips_example/src/modules/profile/domain/entities/profile.dart';
import 'package:orbital_trips_example/src/modules/profile/domain/repositories/profile_repository.dart';
import 'package:orbital_trips_example/src/modules/profile/domain/usecases/profile_usecase.dart';
import 'package:orbital_trips_example/src/modules/profile/presentation/controller/profile_controller.dart';
import 'package:orbital_trips_example/src/modules/profile/presentation/profile_page.dart';

import '../../../helpers/orbital_scope_harness.dart';

void main() {
  testWidgets('C12 profile getOrNull PremiumPerks shows enrolled label', (
    tester,
  ) async {
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<ProfileRepository>(
          (i) => _SuccessProfileRepo(),
        ),
        OrbitalBinding.singleton<ProfileUseCase>(
          (i) => ProfileUseCase(repository: i.get<ProfileRepository>()),
        ),
        OrbitalBinding.singleton<ProfileController>(
          (i) => ProfileController(useCase: i.get<ProfileUseCase>()),
        ),
        OrbitalBinding.singleton<PremiumPerks>(
          (i) => const PremiumPerks(loungeAccessLabel: 'Orbit lounge'),
        ),
      ],
    );
    addTearDown(scope.dispose);
    final routeContext = OrbitalRouteContext(
      uri: Uri.parse('/profile'),
      path: '/profile',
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
              builder: (context) => profileBuild(context, routeContext),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Premium perks: Orbit lounge'), findsOneWidget);
  });

  testWidgets('C12 profile without PremiumPerks binding hides perk line', (
    tester,
  ) async {
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<ProfileRepository>(
          (i) => _SuccessProfileRepo(),
        ),
        OrbitalBinding.singleton<ProfileUseCase>(
          (i) => ProfileUseCase(repository: i.get<ProfileRepository>()),
        ),
        OrbitalBinding.singleton<ProfileController>(
          (i) => ProfileController(useCase: i.get<ProfileUseCase>()),
        ),
      ],
    );
    addTearDown(scope.dispose);
    final routeContext = OrbitalRouteContext(
      uri: Uri.parse('/profile'),
      path: '/profile',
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
              builder: (context) => profileBuild(context, routeContext),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(find.text('Premium perks: not enrolled'), findsOneWidget);
  });

  testWidgets('C12 profile error state still shows enrolled premium label', (
    tester,
  ) async {
    final scope = await createTestOrbitalScope(
      bindings: [
        OrbitalBinding.singleton<ProfileRepository>(
          (i) => _AlwaysFailProfileRepo(),
        ),
        OrbitalBinding.singleton<ProfileUseCase>(
          (i) => ProfileUseCase(repository: i.get<ProfileRepository>()),
        ),
        OrbitalBinding.singleton<ProfileController>(
          (i) => ProfileController(useCase: i.get<ProfileUseCase>()),
        ),
        OrbitalBinding.singleton<PremiumPerks>(
          (i) => const PremiumPerks(loungeAccessLabel: 'Orbit lounge'),
        ),
      ],
    );
    addTearDown(scope.dispose);
    final routeContext = OrbitalRouteContext(
      uri: Uri.parse('/profile'),
      path: '/profile',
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
              builder: (context) => profileBuild(context, routeContext),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.text('Premium perks: Orbit lounge'), findsOneWidget);
  });
}

class _SuccessProfileRepo implements ProfileRepository {
  @override
  Future<Profile> fetch() async =>
      const Profile(id: 'p', name: 'Avery Voyager');
}

class _AlwaysFailProfileRepo implements ProfileRepository {
  @override
  Future<Profile> fetch() async => throw StateError('offline');
}
