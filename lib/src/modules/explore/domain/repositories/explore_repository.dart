import '../entities/explore.dart';

abstract interface class ExploreRepository {
  Future<Explore> fetch();
}
