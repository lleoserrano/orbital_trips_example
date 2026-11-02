/// Ephemeral quote instance created by keyed [OrbitalBinding.factoryAsync].
class QuoteRequest {
  QuoteRequest({required this.tripId, required this.priceEurCents})
    : instanceId = _nextId++;

  final String tripId;
  final int priceEurCents;
  final int instanceId;

  static int _nextId = 0;
}
