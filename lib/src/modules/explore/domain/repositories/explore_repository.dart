import '../entities/explore.dart';

/// Loads fictitious destination data for the Explore tab.
abstract interface class ExploreRepository {
  Future<Explore> fetch();
}
