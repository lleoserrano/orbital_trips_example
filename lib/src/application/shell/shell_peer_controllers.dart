import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../modules/bookings/presentation/controller/bookings_controller.dart';
import '../../modules/trips/presentation/controller/trips_list_controller.dart';

/// Wires cross-tab listeners after eager shell branches mount (S04).
final class ShellPeerControllers {
  TripsListController? tripsList;
  BookingsController? bookings;
  bool _wired = false;

  void registerTrips(TripsListController controller) {
    tripsList = controller;
    _tryWire();
  }

  void registerBookings(BookingsController controller) {
    bookings = controller;
    _tryWire();
  }

  void _tryWire() {
    if (_wired) {
      return;
    }
    final trips = tripsList;
    final bookingsController = bookings;
    if (trips == null || bookingsController == null) {
      return;
    }
    bookingsController.wireTripsList(trips);
    _wired = true;
  }

  @visibleForTesting
  void resetForTesting() {
    tripsList = null;
    bookings = null;
    _wired = false;
  }
}

final shellPeerControllers = ShellPeerControllers();
