import '../entities/bookings.dart';

abstract interface class BookingsRepository {
  Future<Bookings> fetch();
}
