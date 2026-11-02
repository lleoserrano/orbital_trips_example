import 'package:orbital_trips_example/src/modules/booking/domain/entities/trip_summary.dart';
import 'package:orbital_trips_example/src/modules/booking/domain/repositories/booking_repository.dart';

/// Completes after a delay then throws so dispose-during-finish tests (Q07)
/// can observe error emission guards.
final class DelayedThrowingBookingRepository implements BookingRepository {
  @override
  Future<String> completeBooking({
    required TripSummary summary,
    required String passengerName,
    required int priceEurCents,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    throw Exception('booking failed after delay');
  }
}
