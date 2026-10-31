import '../entities/trips.dart';

/// Loads fictitious trip data for the Trips tab.
abstract interface class TripsRepository {
  Future<Trips> fetch();
}
