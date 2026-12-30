import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/number_text.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/state_fade.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/pressure_text.dart';
import '../../../vehicle/presentation/car3d/car_part.dart';
import '../../../vehicle/presentation/cubit/vehicle_cubit.dart';
import '../../../vehicle/presentation/cubit/vehicle_state.dart';
import '../../../vehicle/presentation/widgets/confirm_unlock.dart';
import '../../../vehicle/presentation/widgets/control_row.dart';
import '../../../vehicle/presentation/widgets/light_mode_control.dart';
import '../../../vehicle/presentation/widgets/lock_control.dart';

/// Kontrol untuk bagian yang dipilih. Tanpa pilihan, yang tampil adalah kunci
/// karena paling sering dipakai.
class CarPartControls extends StatelessWidget {
  const CarPartControls({
    super.key,
    required this.part,
    required this.state,
    required this.pressureUnit,
  });

  final CarPart? part;
  final VehicleReady state;
  final PressureUnit pressureUnit;

  @override
  Widget build(BuildContext context) {
    return StateFade(
      stateKey: part ?? 'semua',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in _rows(context).indexed) ...[
            if (index > 0) const Divider(height: 1),
            row,
          ],
        ],
      ),
    );
  }

  List<Widget> _rows(BuildContext context) {
    final cubit = context.read<VehicleCubit>();
    final vehicle = state.vehicle;
    final lock = LockControl(
      isLocked: vehicle.isLocked,
      isPending: state.isPending(VehicleAction.lock),
      onToggle: () => toggleLockWithConfirmation(context, vehicle),
    );
    return switch (part) {
      null => [lock],
      CarPart.doors => [
        lock,
        _switchRow(
          title: 'Alarm',
          isOn: vehicle.isAlarmOn,
          action: VehicleAction.alarm,
          onToggle: cubit.toggleAlarm,
        ),
      ],
      CarPart.lights => [
        LightModeControl(
          mode: vehicle.lightMode,
          isPending: state.isPending(VehicleAction.lights),
          onChanged: cubit.setLightMode,
        ),
      ],
      CarPart.cabin => [
        _switchRow(
          title: 'AC',
          isOn: vehicle.isClimateOn,
          action: VehicleAction.climate,
          onToggle: cubit.toggleClimate,
        ),
        ControlRow(
          title: '${formatNumber(vehicle.cabinTemperatureCelsius)} °C',
          status: 'Suhu kabin sekarang',
        ),
      ],
      CarPart.hood => [
        ControlRow(
          title: vehicle.isHoodOpen ? 'Kap terbuka' : 'Kap tertutup',
          status: vehicle.isHoodOpen
              ? 'Tutup sebelum berjalan'
              : 'Pastikan depannya kosong',
          control: FilledButton.tonal(
            onPressed: state.isPending(VehicleAction.hood)
                ? null
                : cubit.toggleHood,
            child: Text(switch ((
              state.isPending(VehicleAction.hood),
              vehicle.isHoodOpen,
            )) {
              (true, _) => 'Mengirim',
              (_, true) => 'Tutup kap',
              (_, false) => 'Buka kap',
            }),
          ),
        ),
      ],
      CarPart.tires => [
        ControlRow(
          title: formatPressure(vehicle.tirePressureBar, pressureUnit),
          status: 'Tekanan ban',
        ),
        ControlRow(
          title:
              'Depan ${vehicle.brakePads.frontPercent}%, '
              'belakang ${vehicle.brakePads.rearPercent}%',
          status: 'Sisa kampas rem',
        ),
      ],
      CarPart.power => [
        ControlRow(
          title:
              '${vehicle.battery.levelPercent}%, sekitar '
              '${formatNumber(vehicle.battery.rangeKm)} km',
          status: vehicle.battery.isPluggedIn
              ? 'Pengisi daya terhubung'
              : 'Pengisi daya tidak dicolok',
        ),
      ],
    };
  }

  Widget _switchRow({
    required String title,
    required bool isOn,
    required VehicleAction action,
    required VoidCallback onToggle,
  }) {
    final isPending = state.isPending(action);
    return MergeSemantics(
      child: ControlRow(
        title: title,
        status: switch ((isPending, isOn)) {
          (true, _) => 'Mengirim',
          (_, true) => 'Menyala',
          (_, false) => 'Mati',
        },
        control: AppSwitch(
          value: isOn,
          onChanged: isPending ? null : (_) => onToggle(),
        ),
      ),
    );
  }
}
