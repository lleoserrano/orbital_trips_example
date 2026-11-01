import 'package:orbital/orbital.dart';

/// Runtime registration target for "Follow flight" (C13/C15).
class FlightWatcher extends OrbitalLifecycle {
  FlightWatcher({required this.flightNumber});

  final String flightNumber;
  bool following = false;

  void follow() {
    following = true;
  }
}
