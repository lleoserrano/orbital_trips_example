import 'package:flutter_test/flutter_test.dart';
import 'package:orbital/orbital.dart';

/// Resets the Orbital DevTools bridge between tests so router construction
/// in one test does not leak bridge state into the next.
Future<void> testExecutable(Future<void> Function() testMain) async {
  setUp(OrbitalDebugBridge.resetForTesting);
  tearDown(OrbitalDebugBridge.resetForTesting);
  await testMain();
}
