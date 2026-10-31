import '../entities/bookings.dart';

/// Loads fictitious booking data for the Bookings tab.
abstract interface class BookingsRepository {
  Future<Bookings> fetch();
}
