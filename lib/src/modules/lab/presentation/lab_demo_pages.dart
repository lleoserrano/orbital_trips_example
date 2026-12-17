// ignore_for_file: experimental_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:orbital/orbital.dart';

import '../../../application/logging/app_logging.dart';
import '../../../application/router/app_router.dart';
import '../../../application/theme/app_spacing.dart';
import '../../trips/presentation/trips_shell_page.dart';
import '../domain/lab_demos.dart';
import 'lab_mini_router_page.dart';
import 'lab_page.dart';

/// Binding of the router-state probe route, so the probe owns a page scope
/// whose name path shows up on its exiting entry.
final class RouterStateProbeDep {}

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
              ('Factory with lifecycle', factoryWithLifecycle),
            ])
          OutlinedButton(onPressed: () => _run(demo), child: Text(label)),
      ],
    );
  }
}

/// A blocked ticket link carries its token: show the exception's
/// [OrbitalNavigationBlockedException.redactedUri] (P-5), never `uri`.
String _blockedLabel(Object? blocked) => switch (blocked) {
  OrbitalNavigationBlockedException(:final redactedUri) => redactedUri,
  _ => 'none',
};

/// Route state can carry ticket tokens: never show a query on screen.
/// Stack and exiting entries are plain URI strings, so they still need this.
String _redacted(String uri) {
  final query = uri.indexOf('?');
  return query < 0 ? uri : '${uri.substring(0, query)}?<redacted>';
}

Widget labRouterStateProbeBuild(
  BuildContext context,
  OrbitalRouteContext route,
) {
  return Scaffold(
    appBar: AppBar(title: const Text('Router probe')),
    body: const Center(child: Text('Exit probe')),
  );
}

class LabRouterStatePage extends StatefulWidget {
  const LabRouterStatePage({super.key});

  @override
  State<LabRouterStatePage> createState() => _LabRouterStatePageState();
}

class _LabRouterStatePageState extends State<LabRouterStatePage> {
  static const _probeUri = '/lab/router-state/probe';

  OrbitalRouterDelegate? _delegate;
  Animation<double>? _coveredBy;
  late OrbitalRouterDebugSnapshot _snapshot;

  /// Every exiting entry seen so far, keyed by URI and page scope id: an exit
  /// lasts one transition, so the page keeps it after the entry is released.
  final _observedExiting = <String, OrbitalRouterHistoryEntryDebugSnapshot>{};
  bool _popProbeWhenShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final coveredBy = ModalRoute.of(context)?.secondaryAnimation;
    if (!identical(coveredBy, _coveredBy)) {
      _coveredBy?.removeStatusListener(_onCoveredStatus);
      _coveredBy = coveredBy?..addStatusListener(_onCoveredStatus);
    }
    final delegate = context.orbitalRouterDelegate;
    if (identical(delegate, _delegate)) {
      return;
    }
    _delegate?.debugSnapshotListenable.removeListener(_onSnapshotChanged);
    _delegate = delegate;
    // P-6: the router notifies whenever debugSnapshot() may have changed,
    // including when an entry begins and finishes exiting.
    delegate.debugSnapshotListenable.addListener(_onSnapshotChanged);
    _readSnapshot();
  }

  void _readSnapshot() {
    _snapshot = _delegate!.debugSnapshot();
    for (final entry in _snapshot.exitingEntries) {
      _observedExiting['${entry.uri}|${entry.pageScopeId}'] = entry;
    }
  }

  void _onSnapshotChanged() {
    setState(_readSnapshot);
    _popProbeIfShown();
  }

  void _onCoveredStatus(AnimationStatus status) => _popProbeIfShown();

  /// Pops the probe once its push has committed and its transition fully
  /// covers this page. Popping a page mid-push trips a Navigator assertion
  /// (page-based route still pushing).
  void _popProbeIfShown() {
    final probeIsCurrent = _snapshot.stackEntries.any(
      (entry) => entry.isCurrent && entry.uri == _probeUri,
    );
    if (_popProbeWhenShown &&
        probeIsCurrent &&
        !_delegate!.isNavigating &&
        (_coveredBy?.isCompleted ?? true)) {
      _popProbeWhenShown = false;
      unawaited(_delegate!.pop());
    }
  }

  /// Pushes the probe route and pops it once shown; the probe's exit is
  /// captured from the snapshot notifications.
  void _pushAndPopProbe() {
    _popProbeWhenShown = true;
    unawaited(_delegate!.pushNamed(_probeUri));
  }

  @override
  void dispose() {
    _coveredBy?.removeStatusListener(_onCoveredStatus);
    _delegate?.debugSnapshotListenable.removeListener(_onSnapshotChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final delegate = _delegate!;
    final snapshot = _snapshot;
    return _LabScaffold(
      title: 'Router state',
      children: [
        Text('Current: ${_redacted('${delegate.currentUri}')}'),
        Text('Navigating: ${delegate.isNavigating}'),
        Text('Last error: ${delegate.lastError ?? 'none'}'),
        Text('Last blocked: ${_blockedLabel(delegate.engine.lastBlocked)}'),
        Text('Stack: ${snapshot.stackEntries.length}'),
        for (final entry in snapshot.stackEntries)
          Text('• ${_redacted(entry.uri)}'),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Branch engines (ORB-27): count=${snapshot.shellBranchCount} '
          'active=${snapshot.activeBranchIndex}',
          key: const Key('lab_branch_engines'),
        ),
        const Text('Retained page scopes:'),
        for (final scope in snapshot.retainedPageScopes)
          Text('• ${scope.scopeName} (${scope.scopeKind})'),
        Text('Exiting now: ${snapshot.exitingEntries.length}'),
        const Text('Exiting entries observed:'),
        if (_observedExiting.isEmpty)
          const Text('• (none)')
        else
          for (final entry in _observedExiting.values)
            Text(
              '• ${_redacted(entry.uri)}'
              ' scope=${entry.pageScopeId ?? 'n/a'}'
              ' path=${entry.pageScopeNamePath?.join(' → ') ?? 'n/a'}',
            ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: _pushAndPopProbe,
          child: const Text('Push and pop probe'),
        ),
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
  late final _adapter = _CapturingAdapter((_) {});
  OrbitalLoggerConfig? _configBeforeWriter;

  bool get _attached => tripsLogger.adapters.contains(_adapter);

  void _add(OrbitalLogEvent event) {
    if (mounted) {
      setState(() => _lines.insert(0, '${event.name}: ${event.message}'));
    }
  }

  @override
  void initState() {
    super.initState();
    tripsLogger.addEventListener(_add);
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
    tripsLogger.removeEventListener(_add);
    tripsLogger.reconfigure(
      config: tripsLogger.config.copyWith(colored: false),
      writer: (event, formatted) => _add(event),
    );
  }

  @override
  void dispose() {
    tripsLogger.removeEventListener(_add);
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

/// A shell whose branch holds another shell. The outer shell controller
/// rejects it while it is constructed, so neither builder below ever runs:
/// they reuse the Trips shell and Lab index builders.
OrbitalRouter buildLabNestedInvalidRouter() {
  OrbitalShellRoute shell(String path, List<OrbitalModule> branches) =>
      OrbitalShellRoute(
        path: path,
        shellBuilder: tripsShellBuild,
        branches: branches,
      );
  return OrbitalRouter(
    pageFactory: labMiniPage,
    enableDevtoolsBridge: false,
    initialUri: Uri.parse('/outer'),
    modules: [
      OrbitalModule(
        path: '/',
        routes: [
          shell('/outer', [
            OrbitalModule(
              path: '/a',
              routes: [
                shell('/', [
                  OrbitalModule(
                    path: '/b',
                    routes: [OrbitalPageRoute(path: '/', builder: labBuild)],
                  ),
                ]),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
}

class LabNestedShellPage extends StatelessWidget {
  const LabNestedShellPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _LabScaffold(
      title: 'Nested shell',
      children: [
        const Text(
          'An OrbitalShellRoute cannot sit inside another shell branch. Each '
          'branch owns one navigation stack, so mounting a nested shell throws '
          'a FlutterError: "Nested OrbitalShellRoute is not supported."',
        ),
        const SizedBox(height: AppSpacing.md),
        FilledButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const _NestedShellMountProbe(),
            ),
          ),
          child: const Text('Mount nested shell'),
        ),
      ],
    );
  }
}

class _NestedShellMountProbe extends StatefulWidget {
  const _NestedShellMountProbe();

  @override
  State<_NestedShellMountProbe> createState() => _NestedShellMountProbeState();
}

class _NestedShellMountProbeState extends State<_NestedShellMountProbe> {
  late final OrbitalRouter _router = buildLabNestedInvalidRouter();
  FlutterExceptionHandler? _previousOnError;
  ErrorWidgetBuilder? _previousErrorBuilder;
  String? _error;

  void _recordError(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      setState(() => _error = message);
    });
  }

  @override
  void initState() {
    super.initState();
    _previousOnError = FlutterError.onError;
    _previousErrorBuilder = ErrorWidget.builder;
    FlutterError.onError = (details) {
      _recordError(details.exceptionAsString());
      _previousOnError?.call(details);
    };
    ErrorWidget.builder = (details) {
      _recordError(details.exceptionAsString());
      return ErrorWidget(details.exception);
    };
  }

  @override
  void dispose() {
    FlutterError.onError = _previousOnError;
    if (_previousErrorBuilder != null) {
      ErrorWidget.builder = _previousErrorBuilder!;
    }
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nested shell')),
        body: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(_error!, key: const Key('lab_nested_shell_error')),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Nested shell')),
      body: Router.withConfig(config: _router),
    );
  }
}
