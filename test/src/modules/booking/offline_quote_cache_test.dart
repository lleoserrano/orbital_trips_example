import 'package:flutter_test/flutter_test.dart';

import 'package:orbital_trips_example/src/modules/booking/domain/entities/offline_quote_cache.dart';

void main() {
  test('OfflineQuoteCache.close is idempotent', () async {
    final cache = OfflineQuoteCache();
    cache.store(
      const QuoteSnapshot(
        tripId: 'lis-tyo-2027',
        priceEurCents: 100,
        passengerName: 'Sample Traveler',
      ),
    );
    await cache.close();
    await cache.close();
    expect(cache.closed, isTrue);
    expect(cache.closeCount, 1);
    expect(cache.snapshot, isNull);
  });
}
