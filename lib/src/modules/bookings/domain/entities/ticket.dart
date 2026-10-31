/// A single fictitious travel ticket on a booking.
class Ticket {
  const Ticket({
    required this.id,
    required this.routeLabel,
    required this.fromCode,
    required this.toCode,
  });

  final String id;
  final String routeLabel;
  final String fromCode;
  final String toCode;
}
