import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

Widget labMiniRouterBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabMiniRouterPage();

Page<void> labMiniPage({required LocalKey key, required Widget child}) =>
    MaterialPage<void>(key: key, child: child);

Widget labMiniFinishedBuild(BuildContext context, OrbitalRouteContext route) =>
    const Center(child: Text('Raw loading finished'));

/// Holds `/raw-loading` on screen, so the default surface can be observed.
final class LabRawLoadingMiddleware extends OrbitalMiddleware
    implements OrbitalAsyncMiddleware {
  const LabRawLoadingMiddleware(this.delay);

  final Duration delay;

  @override
  Future<OrbitalMiddlewareResult> run(OrbitalRouteContext context) async {
    await Future<void>.delayed(delay);
    return OrbitalMiddlewareResult.continueNavigation;
  }
}

/// A second router from the `orbital` bundle, with the default scope factory
/// and no async builder: `/raw-loading` shows the default loading surface,
/// whose `blocksPop` holds back until the route settles (B01, R25).
OrbitalRouter buildLabMiniRouter({
  Duration rawLoadingDelay = const Duration(seconds: 3),
}) {
  return OrbitalRouter(
    pageFactory: labMiniPage,
    enableDevtoolsBridge: false,
    initialUri: Uri.parse('/'),
    modules: [
      OrbitalModule(
        path: '/',
        routes: [
          OrbitalPageRoute(
            path: '/',
            builder: (context, route) => Center(
              child: FilledButton(
                onPressed: () => context.pushNamed('/raw-loading'),
                child: const Text('Open raw loading'),
              ),
            ),
          ),
          OrbitalPageRoute(
            path: '/raw-loading',
            middlewares: [LabRawLoadingMiddleware(rawLoadingDelay)],
            builder: labMiniFinishedBuild,
          ),
        ],
      ),
    ],
  );
}

class LabMiniRouterPage extends StatefulWidget {
  const LabMiniRouterPage({super.key, this.router});

  final OrbitalRouter? router;

  @override
  State<LabMiniRouterPage> createState() => _LabMiniRouterPageState();
}

class _LabMiniRouterPageState extends State<LabMiniRouterPage> {
  late final OrbitalRouter _router = widget.router ?? buildLabMiniRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mini-router')),
      body: Router.withConfig(config: _router),
    );
  }
}
