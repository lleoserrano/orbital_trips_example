import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

/// Middleware that redirects to itself — the router must stop after
/// `maxRedirects` with a recorded error ([OrbitalRedirectLoopException]),
/// without hanging.
final class _SelfLoopMiddleware extends OrbitalMiddleware {
  const _SelfLoopMiddleware();

  @override
  OrbitalMiddlewareResult run(OrbitalRouteContext context) =>
      OrbitalMiddlewareResult.redirect(context.uri);
}

final _loopModule = OrbitalModule(
  path: '/loop',
  middlewares: const [_SelfLoopMiddleware()],
  routes: [
    OrbitalPageRoute(
      path: '/',
      builder: (context, routeContext) =>
          const Scaffold(body: Center(child: Text('Loop'))),
    ),
  ],
);

void main() {
  testWidgets('redirect loop is stopped by maxRedirects', (tester) async {
    final router = OrbitalRouter(
      pageFactory: MaterialPage<void>.new,
      modules: [_loopModule],
      scopeFactory: const DefaultOrbitalScopeFactory(),
      maxRedirects: 4,
      initialUri: Uri.parse('/loop'),
      enableDevtoolsBridge: false,
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    // The router stopped the loop (it did not hang) and recorded the error
    // on the delegate.
    final error = router.routerDelegate.lastError;
    expect(error, isNotNull);
    expect(error, isA<OrbitalRedirectLoopException>());
    expect((error as OrbitalRedirectLoopException).maxRedirects, 4);
  });
}
