import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/config/app_config_repository_impl.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/splash/splash_startup_options.dart';

void main() {
  test(
    'F5 AppConfigRepositoryImpl respects injected splash startup options',
    () async {
      final options = SplashStartupOptions()..failStartup = true;
      final repository = AppConfigRepositoryImpl(
        restClient: RestClient(),
        startupOptions: options,
      );
      await expectLater(
        repository.fetch(),
        throwsA(isA<StateError>()),
        reason: 'failStartup must be read from injected SplashStartupOptions',
      );
      options.failStartup = false;
      final config = await repository.fetch();
      expect(config.channel, 'preview');
      expect(config.onboardingEnabled, isTrue);
    },
  );
}
