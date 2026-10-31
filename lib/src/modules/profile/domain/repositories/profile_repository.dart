import '../entities/profile.dart';

/// Loads the signed-in user's fictitious profile.
abstract interface class ProfileRepository {
  Future<Profile> fetch();
}
