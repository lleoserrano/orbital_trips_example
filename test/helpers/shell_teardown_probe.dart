import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';
import 'package:orbital_trips_example/src/application/logging/auditing_log_store.dart';

/// Watches the real app's teardown of the shell branches on sign-out.
///
/// `tripsLogger` leaves scope events off, so the probe pairs its
/// `route_navigation` events with the scope disposals [auditingLogStore]
/// records (every app scope goes through `AuditingScopeFactory`). Starting
/// a probe clears the store, so only what happens after it counts.
class ShellTeardownProbe {
  ShellTeardownProbe() {
    auditingLogStore.clear();
    tripsLogger.addEventListener(_onEvent);
  }

  static final _branchScope = RegExp(r'^scope (shell-branch:\d+) ');

  /// The branch scopes already disposed when the router started navigating
  /// to `/auth`; null until it does.
  Set<String>? branchScopesDisposedAtAuthNavigation;

  /// Branch scopes disposed since the probe started.
  Set<String> get branchScopesDisposed => _branchScopes('scope_disposed');

  /// Branch scopes created since the probe started.
  Set<String> get branchScopesCreated => _branchScopes('scope_created');

  Set<String> _branchScopes(String eventName) => {
    for (final entry in auditingLogStore.entries)
      if (entry.name == eventName)
        ?_branchScope.firstMatch(entry.message)?.group(1),
  };

  void _onEvent(OrbitalLogEvent event) {
    if (event.name == OrbitalLogEventName.routeNavigation &&
        event.details['path'] == '/auth') {
      branchScopesDisposedAtAuthNavigation ??= branchScopesDisposed;
    }
  }

  /// Stops listening to `tripsLogger`.
  void dispose() => tripsLogger.removeEventListener(_onEvent);
}

/// The scopes of the four Trips shell branches.
const shellBranchScopes = {
  'shell-branch:0',
  'shell-branch:1',
  'shell-branch:2',
  'shell-branch:3',
};
