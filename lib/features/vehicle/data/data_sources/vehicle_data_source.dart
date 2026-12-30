/// Mengembalikan JSON mentah dan melempar `ConnectionFailure` bila mobil atau
/// server tidak bisa dihubungi.
abstract interface class VehicleDataSource {
  Future<Map<String, dynamic>> fetchVehicle();

  /// Mengirim hanya field yang berubah, lalu mengembalikan status lengkap
  /// setelah perubahan diterapkan.
  Future<Map<String, dynamic>> updateVehicle(Map<String, dynamic> changes);
}
