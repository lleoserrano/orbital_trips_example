import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/privacy/data/repositories/privacy_repository_impl.dart';
import 'package:orbital_trips_example/src/modules/profile/settings/privacy/domain/entities/privacy_log_settings.dart';

void main() {
  test('C19 save reconfigures injected logger from privacy settings', () async {
    final logger = OrbitalLogger(
      config: const OrbitalLoggerConfig(preset: OrbitalLoggerPreset.minimal),
    );
    final repo = PrivacyRepositoryImpl(
      restClient: RestClient(),
      logger: logger,
    );
    final verbose = PrivacyLogSettings(
      preset: OrbitalLoggerPreset.verbose,
      categories: OrbitalLoggerConfig.fromPreset(
        OrbitalLoggerPreset.verbose,
      ).categories,
    );

    await repo.save(verbose);

    expect(
      logger.config.preset,
      OrbitalLoggerPreset.verbose,
      reason: 'C19 save must reconfigure logger preset',
    );
    expect(
      logger.config.allows(OrbitalLogCategory.routeLifecycle),
      isTrue,
      reason: 'C19 verbose preset enables route lifecycle logging',
    );
  });
}
