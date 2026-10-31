/// Fictitious travel ticket (no real carriers or passengers).
class TicketFixture {
  const TicketFixture({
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
