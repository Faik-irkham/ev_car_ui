import '../entities/user_profile.dart';

abstract interface class AccountRepository {
  /// Melempar `Failure` bila gagal.
  Future<UserProfile> fetchProfile();
}
