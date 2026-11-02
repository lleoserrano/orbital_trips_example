/// Holds the latest locked quote offline until the booking module scope
/// disposes (C07).
class OfflineQuoteCache {
  bool closed = false;

  /// How many times [close] ran past the idempotency guard (C07).
  int closeCount = 0;

  QuoteSnapshot? _snapshot;

  QuoteSnapshot? get snapshot => _snapshot;

  void store(QuoteSnapshot snapshot) {
    _snapshot = snapshot;
  }

  Future<void> close() async {
    if (closed) {
      return;
    }
    closeCount++;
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
