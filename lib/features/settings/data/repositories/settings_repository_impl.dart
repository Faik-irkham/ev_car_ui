import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl._(this._preferences);

  static const _pressureUnitKey = 'pressure_unit';
  static const _confirmUnlockKey = 'confirm_unlock';

  final SharedPreferencesWithCache _preferences;

  static Future<SettingsRepositoryImpl> create() async =>
      SettingsRepositoryImpl._(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(
            allowList: {_pressureUnitKey, _confirmUnlockKey},
          ),
        ),
      );

  @override
  AppSettings read() {
    const defaults = AppSettings();
    final unitName = _preferences.getString(_pressureUnitKey);
    return AppSettings(
      pressureUnit:
          PressureUnit.values.asNameMap()[unitName] ?? defaults.pressureUnit,
      confirmUnlock:
          _preferences.getBool(_confirmUnlockKey) ?? defaults.confirmUnlock,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await _preferences.setString(_pressureUnitKey, settings.pressureUnit.name);
    await _preferences.setBool(_confirmUnlockKey, settings.confirmUnlock);
  }
}
