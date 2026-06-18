import '../entities/user_profile.dart';

/// Repository interface for user profile data.
abstract class UserProfileRepository {
  Future<UserProfile?> getProfile();
  Future<void> saveProfile(UserProfile profile);
  Future<void> deleteProfile();
}
