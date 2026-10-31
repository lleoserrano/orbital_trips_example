import '../../../../application/data/fixtures/fictitious_fixtures.dart';
import '../../../../application/rest/rest_client.dart';
import '../../domain/entities/explore.dart';
import '../../domain/repositories/explore_repository.dart';

class ExploreRepositoryImpl implements ExploreRepository {
  ExploreRepositoryImpl({required this._restClient});

  final RestClient _restClient;

  @override
  Future<Explore> fetch() async {
    await _restClient.fakeRequest('/explore');
    return FictitiousFixtures.exploreSummary();
  }
}
