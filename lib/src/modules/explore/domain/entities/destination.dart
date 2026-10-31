/// A fictitious city or region the user can explore.
class Destination {
  const Destination({
    required this.id,
    required this.code,
    required this.displayName,
    required this.region,
  });

  final String id;
  final String code;
  final String displayName;
  final String region;
}
