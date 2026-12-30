import '../entities/vehicle.dart';

/// Satu-satunya sumber status mobil untuk seluruh aplikasi.
///
/// Semua metode yang mengembalikan [Future] melempar `Failure` bila gagal.
/// Status di [watchVehicle] tidak berubah ketika itu terjadi. Bila berhasil,
/// status baru sudah terkirim ke pendengar sebelum [Future]-nya selesai.
abstract interface class VehicleRepository {
  /// Langsung mengirim status terakhir bila ada, lalu setiap perubahannya.
  /// Panggil [refresh] untuk memuat status pertama kali.
  Stream<Vehicle> watchVehicle();

  Future<void> refresh();

  Future<void> setLocked(bool locked);

  Future<void> setClimateOn(bool on);

  Future<void> setAlarmOn(bool on);

  Future<void> setHoodOpen(bool open);

  Future<void> setLightMode(LightMode mode);
}
