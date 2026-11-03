import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

void main() {
  test(
    'C24 logError emits trip_sync_failure when failures category allows',
    () {
      final log = _RecordingAdapter();
      final logger = OrbitalLogger(
        config: const OrbitalLoggerConfig(
          preset: OrbitalLoggerPreset.custom,
          categories: {OrbitalLogCategory.failures},
        ),
        adapters: [log],
      );
      logger.logError('trip_sync_failure', 'sample offline map');
      expect(
        log.events.where((e) => e.name == 'trip_sync_failure'),
        isNotEmpty,
      );
    },
  );

  test('C24 logError is filtered when failures category is disabled', () {
    final log = _RecordingAdapter();
    final logger = OrbitalLogger(
      config: OrbitalLoggerConfig(
        preset: OrbitalLoggerPreset.custom,
        categories: const {OrbitalLogCategory.routeLifecycle},
      ),
      adapters: [log],
    );
    logger.logError('trip_sync_failure', 'sample offline map');
    expect(
      log.events.where((e) => e.name == 'trip_sync_failure'),
      isEmpty,
      reason: 'logError respects failures category gate',
    );
  });
}

final class _RecordingAdapter implements OrbitalLoggerAdapter {
  final events = <OrbitalLogEvent>[];

  @override
  void write(OrbitalLogEvent event, String formattedMessage) {
    events.add(event);
  }
}
