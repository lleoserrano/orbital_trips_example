import 'package:flutter/foundation.dart';

/// Holds the latest locked quote offline until the booking module scope
/// disposes (C07).
class OfflineQuoteCache {
  bool closed = false;
  QuoteSnapshot? _snapshot;

  QuoteSnapshot? get snapshot => _snapshot;

  void store(QuoteSnapshot snapshot) {
    _snapshot = snapshot;
  }

  /// Test hook for C07 (not used in production assertions).
  @visibleForTesting
  static int closeCallCount = 0;

  @visibleForTesting
  static void resetCloseCallCountForTest() {
    closeCallCount = 0;
  }

  Future<void> close() async {
    if (closed) {
      return;
    }
    closeCallCount++;
    closed = true;
    _snapshot = null;
  }
}

class QuoteSnapshot {
  const QuoteSnapshot({
    required this.tripId,
    required this.priceEurCents,
    required this.passengerName,
  });

  final String tripId;
  final int priceEurCents;
  final String passengerName;
}
