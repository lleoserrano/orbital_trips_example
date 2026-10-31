import '../../../../application/rest/rest_client.dart';
import '../../domain/entities/profile.dart';
import '../../domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required this._restClient});

  final RestClient _restClient;

  @override
  Future<Profile> fetch() async {
    await _restClient.fakeRequest('/profile');
    return const Profile(id: '1', name: 'Avery Voyager');
  }
}
