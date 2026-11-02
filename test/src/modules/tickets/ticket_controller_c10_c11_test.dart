import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_crypto.dart';
import 'package:orbital_trips_example/src/modules/tickets/presentation/controller/ticket_controller.dart';

void main() {
  test('C10 onReady refreshes QR payload via TicketCrypto', () {
    fakeAsync((async) {
      final root = OrbitalContainer.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      root.register(OrbitalBinding.singleton<RestClient>((_) => RestClient()));
      root.register(
        OrbitalBinding.lazySingletonAsync<TicketCrypto>((i) async {
          final crypto = TicketCrypto(i.get<RestClient>());
          await crypto.warmUp();
          return crypto;
        }),
      );
      root.register(
        OrbitalBinding.singleton<TicketController>(
          (i) => TicketController(
            ticketId: 'TK-LIS-TYO-0312',
            cryptoFuture: i.getAsync<TicketCrypto>(),
          ),
        ),
      );
      root.initialize();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 2));
      async.flushMicrotasks();

      final controller = root.get<TicketController>();
      expect(controller.state, isA<TicketReady>());
      final ready = controller.state as TicketReady;
      expect(ready.qrPayload, contains('TK-LIS-TYO-0312'));
    });
  });

  test('C11 timer cancelled and isDisposed after scope dispose', () {
    fakeAsync((async) {
      final root = OrbitalContainer.createRoot(
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      root.register(OrbitalBinding.singleton<RestClient>((_) => RestClient()));
      root.register(
        OrbitalBinding.lazySingletonAsync<TicketCrypto>((i) async {
          final crypto = TicketCrypto(i.get<RestClient>());
          await crypto.warmUp();
          return crypto;
        }),
      );
      root.register(
        OrbitalBinding.singleton<TicketController>(
          (i) => TicketController(
            ticketId: 'TK-LIS-TYO-0312',
            cryptoFuture: i.getAsync<TicketCrypto>(),
          ),
        ),
      );
      root.initialize();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 2));
      async.flushMicrotasks();

      final controller = root.get<TicketController>();
      expect(controller.state, isA<TicketReady>());

      root.dispose();
      async.elapse(TicketController.refreshInterval);
      async.flushMicrotasks();
      expect(controller.isDisposed, isTrue);
    });
  });
}
