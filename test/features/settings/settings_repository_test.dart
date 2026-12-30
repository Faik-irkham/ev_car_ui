import 'package:ev_car_ui/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:ev_car_ui/features/settings/domain/entities/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('memakai bawaan, lalu mengingat pilihan setelah dibuka ulang', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    const chosen = AppSettings(
      pressureUnit: PressureUnit.psi,
      confirmUnlock: true,
    );

    final first = await SettingsRepositoryImpl.create();
    expect(first.read(), const AppSettings());
    await first.save(chosen);

    final reopened = await SettingsRepositoryImpl.create();
    expect(reopened.read(), chosen);
  });

  test('nilai tersimpan yang tidak dikenal kembali ke bawaan', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({'pressure_unit': 'atm'});

    final repository = await SettingsRepositoryImpl.create();
    expect(repository.read().pressureUnit, PressureUnit.bar);
  });
}
