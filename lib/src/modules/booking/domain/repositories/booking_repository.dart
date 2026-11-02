import '../entities/trip_summary.dart';

abstract interface class BookingRepository {
  Future<String> completeBooking({
    required TripSummary summary,
    required String passengerName,
    required int priceEurCents,
  });
}
