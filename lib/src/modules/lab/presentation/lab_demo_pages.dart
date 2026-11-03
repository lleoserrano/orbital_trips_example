import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/logging/app_logging.dart';
import '../../../application/router/app_router.dart';
import '../../../application/theme/app_spacing.dart';
import '../domain/lab_demos.dart';

Widget labDiErrorsBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabDiErrorsPage();
Widget labRouterStateBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabRouterStatePage();
Widget labRedirectLoopBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabRedirectLoopPage();
Widget labRoutingConfigBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabRoutingConfigPage();
Widget labLogConsoleBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabLogConsolePage();
Widget labSnapshotBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabSnapshotPage();
Widget labNestedShellBuild(BuildContext context, OrbitalRouteContext route) =>
    const LabNestedShellPage();

class _LabScaffold extends StatelessWidget {
  const _LabScaffold({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: children,
      ),
    );
  }
}

class LabDiErrorsPage extends StatefulWidget {
  const LabDiErrorsPage({super.key});

  @override
  State<LabDiErrorsPage> createState() => _LabDiErrorsPageState();
}

class _LabDiErrorsPageState extends State<LabDiErrorsPage> {
  final _results = <LabDemoResult>[];

  Future<void> _run(Future<LabDemoResult> Function() demo) async {
    final result = await demo();
    if (mounted) {
      setState(() => _results.insert(0, result));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _LabScaffold(
      title: 'DI errors',
      children: [
        for (final result in _results)
          ListTile(title: Text(result.title), subtitle: Text(result.outcome)),
        for (final (label, demo)
            in <(String, Future<LabDemoResult> Function())>[
              ('Get before ready', getBeforeReady),
              ('Cyclic graph', cyclicGraph),
              ('Missing binding', missingBinding),
              ('Disposed scope', disposedScopeResolver),
              ('Slow dispose', slowDispose),
              ('Invalid routes', invalidRoutes),
              ('Module id collision', moduleIdCollision),
            ])
          OutlinedButton(onPressed: () => _run(demo), child: Text(label)),
      ],
    );
  }
}

/// Route state can carry ticket tokens: never show a query on screen.
String _redacted(String uri) {
  final query = uri.indexOf('?');
  return query < 0 ? uri : '${uri.substring(0, query)}?<redacted>';
}

class LabRouterStatePage extends StatelessWidget {
  const LabRouterStatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final delegate = context.orbitalRouterDelegate;
    final snapshot = delegate.debugSnapshot();
    return _LabScaffold(
      title: 'Router state',
      children: [
        Text('Current: ${_redacted('${delegate.currentUri}')}'),
        Text('Navigating: ${delegate.isNavigating}'),
        Text('Last error: ${delegate.lastError ?? 'none'}'),
        Text('Stack: ${snapshot.stackEntries.length}'),
        for (final entry in snapshot.stackEntries)
          Text('• ${_redacted(entry.uri)}'),
      ],
    );
  }
}

class LabRedirectLoopPage extends StatelessWidget {
  const LabRedirectLoopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _LabScaffold(
      title: 'Redirect loop',
      children: [
        Text(
          'Two routes redirect to each other. The router stops after '
          '${AppRouter.maxRedirects} redirects.',
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: () =>
              context.orbitalRouterDelegate.pushNamed('/lab/redirect-loop/a'),
          child: const Text('Simulate loop'),
        ),
      ],
    );
  }
}

/// Keeps the events the logger delivers while the demo is open.
final class _CapturingAdapter implements OrbitalLoggerAdapter {
  _CapturingAdapter(this.onEvent);

  final void Function(OrbitalLogEvent event) onEvent;

  @override
  void write(OrbitalLogEvent event, String formattedMessage) => onEvent(event);
}

class LabRoutingConfigPage extends StatefulWidget {
  const LabRoutingConfigPage({super.key});

  @override
  State<LabRoutingConfigPage> createState() => _LabRoutingConfigPageState();
}

class _LabRoutingConfigPageState extends State<LabRoutingConfigPage> {
  late final _adapter = _CapturingAdapter((event) {
    if (event.name == 'routing_config_update_failure' && mounted) {
      setState(() => _refused = true);
    }
  });
  var _refused = false;

  @override
  void initState() {
    super.initState();
    tripsLogger.addAdapter(_adapter);
  }

  @override
  void dispose() {
    tripsLogger.removeAdapter(_adapter);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _LabScaffold(
      title: 'Routing config',
      children: [
        const Text(
          'Swap config applies outside the shell. With the shell mounted the '
          'router refuses it and logs routing_config_update_failure.',
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: AppRouter.swapRoutingConfig,
          child: const Text('Swap config'),
        ),
        OutlinedButton(
          onPressed: () =>
              context.orbitalRouterDelegate.pushNamed('/lab-swapped'),
          child: const Text('Open swapped route'),
        ),
        if (_refused) const Text('Refused: routing_config_update_failure'),
      ],
    );
  }
}

class LabLogConsolePage extends StatefulWidget {
  const LabLogConsolePage({super.key});

  @override
  State<LabLogConsolePage> createState() => _LabLogConsolePageState();
}

class _LabLogConsolePageState extends State<LabLogConsolePage> {
  final _lines = <String>[];
  late final _adapter = _CapturingAdapter(_add);
  OrbitalLoggerConfig? _configBeforeWriter;

  bool get _attached => tripsLogger.adapters.contains(_adapter);

  void _add(OrbitalLogEvent event) {
    if (mounted) {
      setState(() => _lines.insert(0, '${event.name}: ${event.message}'));
    }
  }

  void _toggleAdapter() {
    setState(() {
      if (_attached) {
        tripsLogger.removeAdapter(_adapter);
      } else {
        tripsLogger.addAdapter(_adapter);
      }
    });
  }

  void _useLegacyWriter() {
    _configBeforeWriter ??= tripsLogger.config;
    tripsLogger.reconfigure(
      config: tripsLogger.config.copyWith(colored: false),
      writer: (event, formatted) => _add(event),
    );
  }

  @override
  void dispose() {
    tripsLogger.removeAdapter(_adapter);
    if (_configBeforeWriter case final config?) {
      tripsLogger.reconfigure(config: config, writer: (event, formatted) {});
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _LabScaffold(
      title: 'Log console',
      children: [
        FilledButton(
          onPressed: _toggleAdapter,
          child: Text(_attached ? 'Remove adapter' : 'Add adapter'),
        ),
        OutlinedButton(
          onPressed: _useLegacyWriter,
          child: const Text('Use legacy writer'),
        ),
        OutlinedButton(
          onPressed: () => context.pushNamed('/lab/router-state'),
          child: const Text('Navigate to log an event'),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final line in _lines.take(30)) Text(line, maxLines: 2),
      ],
    );
  }
}

class LabSnapshotPage extends StatefulWidget {
  const LabSnapshotPage({super.key});

  @override
  State<LabSnapshotPage> createState() => _LabSnapshotPageState();
}

class _LabSnapshotPageState extends State<LabSnapshotPage> {
  OrbitalDebugBridgeHandle? _handle;

  void _acquire() {
    setState(() {
      _handle = OrbitalDebugBridge.enable(
        logger: tripsLogger,
        appId: AppRouter.devtoolsAppId,
      );
    });
  }

  void _release() {
    setState(() {
      _handle?.dispose();
      _handle = null;
    });
  }

  @override
  void dispose() {
    _handle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final health = OrbitalDebugBridge.controller?.snapshot().health;
    return _LabScaffold(
      title: 'Debug snapshot',
      children: [
        Text('Bridge enabled: ${OrbitalDebugBridge.isEnabled}'),
        Text('Errors: ${health?.errorCount ?? 'n/a'}'),
        Text('Warnings: ${health?.warningCount ?? 'n/a'}'),
        Text(
          'Issues: ${health?.issues.map((i) => i.code).join(', ') ?? 'n/a'}',
        ),
        const SizedBox(height: AppSpacing.md),
        if (_handle == null)
          FilledButton(onPressed: _acquire, child: const Text('Acquire handle'))
        else
          OutlinedButton(
            onPressed: _release,
            child: const Text('Dispose handle'),
          ),
      ],
    );
  }
}

class LabNestedShellPage extends StatelessWidget {
  const LabNestedShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const _LabScaffold(
      title: 'Nested shell',
      children: [
        Text(
          'An OrbitalShellRoute cannot sit inside another shell branch. Each '
          'branch owns one navigation stack, so mounting a nested shell throws '
          'a FlutterError: "Nested OrbitalShellRoute is not supported."',
        ),
      ],
    );
  }
}
