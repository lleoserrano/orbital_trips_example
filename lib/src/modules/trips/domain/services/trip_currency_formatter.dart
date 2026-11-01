/// Formats trip budget amounts for a currency code (keyed bindings C08).
abstract interface class TripCurrencyFormatter {
  String format(int amountCents);
}

/// Bound under `OrbitalKey('EUR')` in the trips module.
class EurTripCurrencyFormatter implements TripCurrencyFormatter {
  @override
  String format(int amountCents) {
    final euros = amountCents / 100;
    return '€${euros.toStringAsFixed(2)}';
  }
}

/// Bound under `OrbitalKey('JPY')` in the trips module.
class JpyTripCurrencyFormatter implements TripCurrencyFormatter {
  @override
  String format(int amountCents) {
    return '¥$amountCents';
  }
}
