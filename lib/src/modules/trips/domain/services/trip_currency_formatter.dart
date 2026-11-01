/// Formats trip budget amounts for a currency code (keyed bindings C08).
abstract interface class TripCurrencyFormatter {
  String format(int amountCents);
}
