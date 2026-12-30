/// Mengembalikan JSON mentah dan melempar `ConnectionFailure` bila server
/// tidak bisa dihubungi.
abstract interface class AccountDataSource {
  Future<Map<String, dynamic>> fetchProfile();
}
