import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/tickets/domain/services/ticket_crypto.dart';
import 'package:orbital_trips_example/src/modules/tickets/presentation/controller/ticket_controller.dart';

OrbitalContainer _scope(FakeAsync async) {
  final crypto = TicketCrypto(RestClient())..warmUp();
  async.elapse(const Duration(seconds: 2));
  final root = OrbitalContainer.createRoot(
    logger: OrbitalLogger(config: const OrbitalLoggerConfig(enabled: false)),
  );
  root.register(
    OrbitalBinding.lazySingleton<TicketController>(
      (_) => TicketController(ticketId: 'OB-PASS-QXX-QXN-0312', crypto: crypto),
    ),
  );
  root.initialize();
  async.flushMicrotasks();
  return root;
}

void main() {
  test('C10 onReady refreshes the QR and the periodic timer refreshes it '
      'again', () {
    fakeAsync((async) {
      final root = _scope(async);
      expect(async.periodicTimerCount, 0);

      final controller = root.get<TicketController>();
      expect(
        controller.state,
        isA<TicketReady>(),
        reason: 'C10 onReady must refresh the QR before any timer tick',
      );
      final first = controller.state as TicketReady;
      expect(first.qrPayload, 'orbit-signing-v1:OB-PASS-QXX-QXN-0312');
      expect(async.periodicTimerCount, 1);

      async.elapse(TicketController.refreshInterval);
      expect(identical(controller.state, first), isFalse);
      expect(controller.state, isA<TicketReady>());

      root.dispose();
      async.flushMicrotasks();
    });
  });

  test('C10 periodic refresh waits 30 seconds between ticks', () {
    fakeAsync((async) {
      final root = _scope(async);
      final controller = root.get<TicketController>();
      final first = controller.state as TicketReady;

      async.elapse(const Duration(seconds: 29));
      expect(
        identical(controller.state, first),
        isTrue,
        reason: 'C10 must not refresh the QR before 30s',
      );

      async.elapse(const Duration(seconds: 1));
      expect(
        identical(controller.state, first),
        isFalse,
        reason: 'C10 must refresh the QR at 30s',
      );

      root.dispose();
      async.flushMicrotasks();
    });
  });

  test('C11 exit cancels the refresh timer and isDisposed is true', () {
    fakeAsync((async) {
      final root = _scope(async);
      final controller = root.get<TicketController>();
      expect(async.periodicTimerCount, 1);
      expect(controller.isDisposed, isFalse);

      root.dispose();
      async.flushMicrotasks();

      expect(async.periodicTimerCount, 0);
      expect(controller.isDisposed, isTrue);
    });
  });
}
