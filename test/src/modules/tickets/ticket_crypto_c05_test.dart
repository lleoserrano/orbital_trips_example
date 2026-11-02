import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_crypto.dart';
import 'package:orbital_trips_example/src/modules/tickets/tickets_module.dart';

import '../../../helpers/test_router.dart';

void main() {
  test(
    'C05 TicketCrypto lazySingletonAsync resolves before controller',
    () async {
      final scope = OrbitalContainer.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      scope.register(
        OrbitalBinding.singleton<RestClient>((_) => FlakyRestClient()),
      );
      for (final binding in ticketsModule.bindings) {
        scope.register(binding);
      }
      await scope.initialize();
      final crypto = await scope.getAsync<TicketCrypto>();
      expect(
        crypto.qrPayloadFor('TK-LIS-TYO-0312'),
        contains('TK-LIS-TYO-0312'),
      );
      await scope.dispose();
    },
  );
}
