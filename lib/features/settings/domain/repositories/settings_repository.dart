import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  /// Nilai yang belum pernah disimpan memakai bawaan [AppSettings].
  AppSettings read();

  Future<void> save(AppSettings settings);
}
