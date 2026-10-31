import 'ticket.dart';

/// A fictitious booking aggregate with its tickets.
class Bookings {
  const Bookings({required this.id, required this.name, required this.tickets});

  final String id;
  final String name;
  final List<Ticket> tickets;
}
