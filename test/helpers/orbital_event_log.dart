import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

/// Records every event a verbose, console-silent [OrbitalLogger] emits, so
/// tests can assert the order in which Orbital did things.
class OrbitalEventLog {
  OrbitalEventLog() {
    logger.addEventListener(events.add);
  }

  /// Logger to hand to the router or a scope under test.
  final logger = OrbitalLogger(
    config: const OrbitalLoggerConfig.verbose(colored: false),
    adapters: const [],
  );

  /// Every event, oldest first.
  final events = <OrbitalLogEvent>[];

  /// Events named [name] (see [OrbitalLogEventName]), oldest first.
  List<OrbitalLogEvent> named(String name) =>
      events.where((event) => event.name == name).toList();

  /// Names of the scopes created and not yet disposed.
  Set<String> get liveScopes {
    final live = <String>{};
    for (final event in events) {
      final name = event.details['scopeName'] as String?;
      if (name == null) continue;
      if (event.name == OrbitalLogEventName.scopeCreated) live.add(name);
      if (event.name == OrbitalLogEventName.scopeDisposed) live.remove(name);
    }
    return live;
  }

  /// Names of the shell branch scopes disposed after event [from] and
  /// before the router starts navigating to [path], in order.
  ///
  /// Fails the test if no navigation to [path] follows [from].
  List<String> branchScopesDisposedBeforeNavigatingTo(
    String path, {
    required int from,
  }) {
    final navigation = events.indexWhere(
      (event) =>
          event.name == OrbitalLogEventName.routeNavigation &&
          event.details['path'] == path,
      from,
    );
    if (navigation == -1) {
      throw TestFailure('no navigation to $path after event $from');
    }
    return [
      for (final event in events.sublist(from, navigation))
        if (event.name == OrbitalLogEventName.scopeDisposed &&
            '${event.details['scopeName']}'.startsWith('shell-branch:'))
          event.details['scopeName']! as String,
    ];
  }
}
