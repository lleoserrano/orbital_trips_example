import 'package:orbital/orbital.dart';

import '../services/trip_currency_formatter.dart';

/// Runtime registration target for "Follow flight" (C13/C15).
class FlightWatcher extends OrbitalLifecycle {
  FlightWatcher({required this.flightNumber});

  final String flightNumber;
  bool following = false;

  void follow() {
    following = true;
  }
}

class EurTripCurrencyFormatter implements TripCurrencyFormatter {
  @override
  String format(int amountCents) {
    final euros = amountCents / 100;
    return '€${euros.toStringAsFixed(2)}';
  }
}

class JpyTripCurrencyFormatter implements TripCurrencyFormatter {
  @override
  String format(int amountCents) {
    return '¥$amountCents';
  }
}
