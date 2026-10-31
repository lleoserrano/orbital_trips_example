import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/logging/app_logging.dart';

void main() {
  test('custom config keeps navigation and drops injector get noise', () {
    expect(
      tripsLogger.config.allows(OrbitalLogCategory.routeLifecycle),
      isTrue,
    );
    expect(tripsLogger.config.allows(OrbitalLogCategory.redirect), isTrue);
    expect(tripsLogger.config.allows(OrbitalLogCategory.injectorGet), isFalse);
    expect(tripsLogger.config.preset, OrbitalLoggerPreset.custom);
  });

  test('format wraps route events with the brand palette reset sequence', () {
    final formatted = tripsLogger.format(
      OrbitalLogEvent(
        domain: OrbitalLogDomain.route,
        name: OrbitalLogEventName.routeNavigation,
        message: 'navigated',
      ),
    );
    expect(formatted, contains('navigated'));
    expect(formatted, contains(tripsLogger.palette.reset));
    expect(formatted, contains(tripsLogger.palette.green));
  });
}
