import 'destination.dart';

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
