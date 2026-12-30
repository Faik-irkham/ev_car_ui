/// Mengembalikan JSON mentah dan melempar `ConnectionFailure` bila server
/// tidak bisa dihubungi.
abstract interface class TripDataSource {
  /// `null` bila belum ada perjalanan.
  Future<Map<String, dynamic>?> fetchLastTrip();
}
