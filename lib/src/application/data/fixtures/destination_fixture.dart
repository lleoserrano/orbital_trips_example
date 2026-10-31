/// Fictitious destination (sample place codes only — no real airports).
class DestinationFixture {
  const DestinationFixture({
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
