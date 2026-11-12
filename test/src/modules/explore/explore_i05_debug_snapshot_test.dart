import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/auditing_scope_factory.dart';
import 'package:orbital_trips_example/src/application/widgets/skeletons/skeleton_explore.dart';
import 'package:orbital_trips_example/src/modules/explore/domain/services/weather_service.dart';
import 'package:orbital_trips_example/src/modules/explore/explore_module.dart';

import '../../../helpers/test_router.dart';

OrbitalScope _moduleScope(OrbitalScope scope) {
  var current = scope;
  while (!current.name.startsWith('module:') && current.parent != null) {
    current = current.parent!;
  }
  return current;
}

OrbitalBindingDebugSnapshot _weatherBinding(OrbitalScopeDebugSnapshot snap) {
  return snap.bindings.firstWhere(
    (binding) => binding.type.contains('WeatherService'),
  );
}

void main() {
  testWidgets(
    'I05 Explore module debugSnapshot pending then ready WeatherService',
    (tester) async {
      await tester.pumpWidget(
        testApp(modules: [exploreModule], initialUri: '/explore'),
      );
      await pumpRouteSettled(tester);
      expect(find.byType(SkeletonExplore), findsOneWidget);

      final moduleScope = _moduleScope(
        tester.element(find.byType(SkeletonExplore)).orbitalScope,
      );
      final container = innerOrbitalContainer(moduleScope);
      var snapshot = container.debugSnapshot();
      var weather = _weatherBinding(snapshot);
      expect(weather.isPending, isTrue);
      expect(weather.isReady, isFalse);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      snapshot = container.debugSnapshot();
      weather = _weatherBinding(snapshot);
      expect(weather.isPending, isFalse);
      expect(weather.isReady, isTrue);
      expect(moduleScope.get<WeatherService>(), isA<WeatherService>());
    },
  );
}
