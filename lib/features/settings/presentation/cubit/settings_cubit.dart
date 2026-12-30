import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsCubit extends Cubit<AppSettings> {
  SettingsCubit(this._repository) : super(_repository.read());

  final SettingsRepository _repository;

  Future<void> setPressureUnit(PressureUnit unit) =>
      _update(state.copyWith(pressureUnit: unit));

  Future<void> setConfirmUnlock(bool confirm) =>
      _update(state.copyWith(confirmUnlock: confirm));

  Future<void> _update(AppSettings settings) {
    emit(settings);
    return _repository.save(settings);
  }
}
