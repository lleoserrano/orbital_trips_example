import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/config/app_config_repository_impl.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';

void main() {
  test(
    'F5 AppConfigRepositoryImpl uses default splash startup options',
    () async {
      final repository = AppConfigRepositoryImpl(restClient: RestClient());
      final config = await repository.fetch();
      expect(config.channel, 'preview');
      expect(config.onboardingEnabled, isTrue);
    },
  );
}
