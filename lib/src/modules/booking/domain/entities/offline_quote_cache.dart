/// Holds the latest locked quote offline until the booking module scope
/// disposes (C07).
class OfflineQuoteCache {
  bool closed = false;
  QuoteSnapshot? _snapshot;

  QuoteSnapshot? get snapshot => _snapshot;

  void store(QuoteSnapshot snapshot) {
    _snapshot = snapshot;
  }

  Future<void> close() async {
    if (closed) {
      return;
    }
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
