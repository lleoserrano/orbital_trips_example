import '../entities/trip_summary.dart';
import '../repositories/booking_repository.dart';

class BookingUseCase {
  BookingUseCase({required this._repository});

  final BookingRepository _repository;

  Future<String> finish({
    required TripSummary summary,
    required String passengerName,
    required int priceEurCents,
  }) {
    return _repository.completeBooking(
      summary: summary,
      passengerName: passengerName,
      priceEurCents: priceEurCents,
    );
  }
}
