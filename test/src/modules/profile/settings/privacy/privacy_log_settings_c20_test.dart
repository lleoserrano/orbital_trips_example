import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/privacy/domain/entities/privacy_log_settings.dart';

void main() {
  test('C20 allows reflects category membership after copyWith toggles', () {
    const settings = PrivacyLogSettings(
      preset: OrbitalLoggerPreset.normal,
      categories: {OrbitalLogCategory.routeLifecycle},
    );
    expect(settings.allows(OrbitalLogCategory.routeLifecycle), isTrue);
    expect(settings.allows(OrbitalLogCategory.failures), isFalse);

    final trimmed = settings.copyWith(failures: false, routeLifecycle: false);
    expect(
      trimmed.allows(OrbitalLogCategory.routeLifecycle),
      isFalse,
      reason: 'copyWith(false) removes the category',
    );
  });
}
