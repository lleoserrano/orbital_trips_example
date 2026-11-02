import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/application/rest/rest_client.dart';
import 'package:orbital_trips_example/src/modules/booking/booking_module.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';
import 'package:orbital_trips_example/src/modules/booking/presentation/controller/booking_wizard_controller.dart';

void main() {
  test(
    'I04 ordered teardown waits for dispose callback within disposeTimeout',
    () {
      fakeAsync((async) {
        final log = <String>[];
        final root = OrbitalContainer.createRoot(
          disposeTimeout: const Duration(seconds: 3),
          logger: OrbitalLogger(
            config: const OrbitalLoggerConfig(enabled: false),
          ),
        );
        root.register(
          OrbitalBinding.singleton<RestClient>((_) => RestClient()),
        );
        for (final binding in bookingModule.bindings) {
          if (binding.valueType == OfflineQuoteCache) {
            root.register(
              OrbitalBinding.singleton<OfflineQuoteCache>(
                (_) => _SlowCloseCache(log),
                dispose: (cache) => cache.close(),
              ),
            );
            continue;
          }
          root.register(binding);
        }
        root.register(
          OrbitalBinding.singleton<_TeardownProbe>((i) {
            i.get<BookingWizardController>();
            return _TeardownProbe();
          }, dispose: (_) => log.add('dependent-dispose')),
        );

        root.initialize();
        async.flushMicrotasks();
        root.get<_TeardownProbe>();

        root.dispose();
        async.elapse(const Duration(milliseconds: 400));
        expect(log, contains('dependent-dispose'));
        expect(log, contains('cache-close-start'));
        expect(
          log.indexOf('dependent-dispose'),
          lessThan(log.indexOf('cache-close-start')),
        );
        async.elapse(const Duration(milliseconds: 500));
        async.flushMicrotasks();
        expect(log, contains('cache-close-end'));
        expect(log.last, 'cache-close-end');
      });
    },
  );
}

class _SlowCloseCache extends OfflineQuoteCache {
  _SlowCloseCache(this.log);

  final List<String> log;

  @override
  Future<void> close() async {
    log.add('cache-close-start');
    await Future<void>.delayed(const Duration(milliseconds: 800));
    log.add('cache-close-end');
    await super.close();
  }
}

class _TeardownProbe {}
