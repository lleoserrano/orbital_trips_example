/// Ephemeral quote instance created by keyed [OrbitalBinding.factoryAsync].
class QuoteRequest {
  QuoteRequest({required this.tripId, required this.priceEurCents});

  final String tripId;
  final int priceEurCents;
}
