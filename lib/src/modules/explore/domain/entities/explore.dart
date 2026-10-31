import 'destination.dart';

/// A fictitious destination catalog for the Explore tab.
class Explore {
  const Explore({
    required this.id,
    required this.name,
    required this.destinations,
  });

  final String id;
  final String name;
  final List<Destination> destinations;
}
