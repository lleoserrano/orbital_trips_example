import 'package:flutter_test/flutter_test.dart';
import 'package:orbital_trips_example/src/application/logging/auditing_log_store.dart';

void main() {
  test('ring buffer drops entries beyond maxEntries', () {
    final store = AuditingLogStore(maxEntries: 2);
    store.log('a', 'one');
    store.log('b', 'two');
    store.log('c', 'three');
    expect(store.entries, hasLength(2));
    expect(store.entries.first.message, 'three');
  });

  test('clear removes all entries', () {
    final store = AuditingLogStore();
    store.log('a', 'one');
    store.clear();
    expect(store.entries, isEmpty);
  });
}
