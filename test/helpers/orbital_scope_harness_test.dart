import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

import 'orbital_scope_harness.dart';

void main() {
  testWidgets('OrbitalScopeProvider harness exposes scope to the subtree', (
    tester,
  ) async {
    final scope = await createTestOrbitalScope(
      bindings: [OrbitalBinding.singleton<int>((i) => 7)],
    );
    addTearDown(scope.dispose);

    await pumpWithOrbitalScope(
      tester,
      scope: scope,
      child: Builder(
        builder: (context) {
          expect(context.orbitalScope, same(scope));
          expect(context.orbitalScope.get<int>(), 7);
          return const Text('scoped');
        },
      ),
    );

    expect(find.text('scoped'), findsOneWidget);
  });
}
