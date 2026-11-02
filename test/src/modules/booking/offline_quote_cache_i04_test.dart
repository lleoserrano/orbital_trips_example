import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';

void main() {
  test(
    'I04 ordered teardown waits for dispose callback within disposeTimeout',
    () async {
      final log = <String>[];
      final root = OrbitalContainer.createRoot(
        disposeTimeout: const Duration(seconds: 3),
        logger: OrbitalLogger(
          config: const OrbitalLoggerConfig(enabled: false),
        ),
      );
      addTearDown(root.dispose);
      root.register(
        OrbitalBinding.singleton<_SlowCloseCache>(
          (_) => _SlowCloseCache(log),
          dispose: (cache) => cache.close(),
        ),
      );
      root.register(
        OrbitalBinding.singleton<int>((_) {
          log.add('ready');
          return 1;
        }),
      );

      await root.initialize();
      expect(root.get<int>(), 1);
      final disposeFuture = root.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(log, contains('cache-close-start'));
      await disposeFuture;
      expect(log, contains('cache-close-end'));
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
