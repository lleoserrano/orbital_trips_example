part of 'ticket_controller.dart';

sealed class TicketState {
  const TicketState();
}

final class TicketInitial extends TicketState {
  const TicketInitial();
}

final class TicketReady extends TicketState {
  const TicketReady({required this.qrPayload, required this.refreshedAt});

  final String qrPayload;
  final DateTime refreshedAt;
}
