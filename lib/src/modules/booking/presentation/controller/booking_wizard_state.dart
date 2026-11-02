part of 'booking_wizard_controller.dart';

sealed class BookingWizardState {}

final class BookingWizardInitial extends BookingWizardState {}

final class BookingWizardReady extends BookingWizardState {
  BookingWizardReady({required this.summary, required this.passengerName});

  final TripSummary summary;
  final String passengerName;
}

final class BookingWizardFinishing extends BookingWizardState {
  BookingWizardFinishing({required this.summary, required this.passengerName});

  final TripSummary summary;
  final String passengerName;
}

final class BookingWizardError extends BookingWizardState {
  BookingWizardError(this.message);

  final String message;
}
