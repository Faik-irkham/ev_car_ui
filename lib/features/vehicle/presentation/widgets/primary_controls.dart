import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/adaptive_pair.dart';
import '../cubit/vehicle_cubit.dart';
import '../cubit/vehicle_state.dart';
import 'lock_card.dart';
import 'switch_card.dart';

/// Kunci, AC, dan alarm. Dipakai di Beranda dan tab Mobil.
class PrimaryControls extends StatelessWidget {
  const PrimaryControls({super.key, required this.state});

  final VehicleReady state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VehicleCubit>();
    final vehicle = state.vehicle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        LockCard(
          isLocked: vehicle.isLocked,
          isPending: state.isPending(VehicleAction.lock),
          onToggle: cubit.toggleLock,
        ),
        AdaptivePair(
          first: SwitchCard(
            icon: Icons.ac_unit_rounded,
            label: 'AC',
            isOn: vehicle.isClimateOn,
            isPending: state.isPending(VehicleAction.climate),
            onToggle: cubit.toggleClimate,
          ),
          second: SwitchCard(
            icon: Icons.shield_rounded,
            label: 'Alarm',
            isOn: vehicle.isAlarmOn,
            isPending: state.isPending(VehicleAction.alarm),
            onToggle: cubit.toggleAlarm,
          ),
        ),
      ],
    );
  }
}
