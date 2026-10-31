import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

/// Pumps [child] under an [OrbitalScopeProvider] for isolated widget tests.
Future<OrbitalScope> pumpWithOrbitalScope(
  WidgetTester tester, {
  required OrbitalScope scope,
  OrbitalRouteContext? routeContext,
  required Widget child,
}) async {
  final resolvedRouteContext =
      routeContext ??
      OrbitalRouteContext(
        uri: Uri.parse('/'),
        path: '/',
        pathParams: const {},
        queryParams: const {},
        queryParametersAll: const {},
        fragment: '',
        arguments: null,
        scope: scope,
      );

  await tester.pumpWidget(
    MaterialApp(
      home: OrbitalScopeProvider(
        scope: scope,
        routeContext: resolvedRouteContext,
        child: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return scope;
}

/// Creates a root scope with optional [bindings], ready for [pumpWithOrbitalScope].
Future<OrbitalScope> createTestOrbitalScope({
  List<OrbitalBinding> bindings = const [],
  OrbitalLogger? logger,
}) async {
  final scope = const DefaultOrbitalScopeFactory().createRoot(
    logger:
        logger ??
        OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
  );
  for (final binding in bindings) {
    scope.register(binding);
  }
  await scope.initialize();
  return scope;
}
