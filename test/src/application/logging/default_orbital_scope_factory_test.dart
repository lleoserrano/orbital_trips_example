import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

void main() {
  test('createRoot scope inherits the factory dispose timeout', () {
    const factory = DefaultOrbitalScopeFactory(
      disposeTimeout: Duration(milliseconds: 7),
    );
    final root = factory.createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );
    expect(root.disposeTimeout, const Duration(milliseconds: 7));

    final defaultRoot = const DefaultOrbitalScopeFactory().createRoot(
      logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
    );
    expect(defaultRoot.disposeTimeout, const Duration(seconds: 10));
  });
}
