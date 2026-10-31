import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

void main() {
  test('DefaultOrbitalScopeFactory default dispose timeout is ten seconds', () {
    final root = const DefaultOrbitalScopeFactory().createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );
    expect(root.disposeTimeout, const Duration(seconds: 10));
  });

  test('DefaultOrbitalScopeFactory accepts a custom dispose timeout', () {
    const factory = DefaultOrbitalScopeFactory(
      disposeTimeout: Duration(milliseconds: 7),
    );
    final root = factory.createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );
    expect(root.disposeTimeout, const Duration(milliseconds: 7));
  });
}
