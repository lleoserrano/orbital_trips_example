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

  test('brand palette is applied in format()', () {
    expect(tripsLogger.palette.cyan, '\x1b[38;5;37m');
    expect(tripsLogger.palette.blue, '\x1b[38;5;31m');
    expect(tripsLogger.palette.reset, '\x1b[0m');

    final formatted = tripsLogger.format(
      OrbitalLogEvent(
        domain: OrbitalLogDomain.route,
        name: OrbitalLogEventName.routeNavigation,
        message: 'navigated',
      ),
    );
    expect(formatted, contains(tripsLogger.palette.green));
  });
}
