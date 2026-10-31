import '../entities/profile.dart';

abstract interface class ProfileRepository {
  Future<Profile> fetch();
}
