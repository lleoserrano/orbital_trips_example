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
}
