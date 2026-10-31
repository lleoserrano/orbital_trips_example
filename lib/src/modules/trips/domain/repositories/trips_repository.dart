import '../entities/trips.dart';

abstract interface class TripsRepository {
  Future<Trips> fetch();
}
