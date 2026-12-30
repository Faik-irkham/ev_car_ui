import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../vehicle/presentation/cubit/vehicle_cubit.dart';
import '../../../vehicle/presentation/cubit/vehicle_state.dart';
import '../../../vehicle/presentation/widgets/light_mode_card.dart';
import '../../../vehicle/presentation/widgets/primary_controls.dart';

class ControlsTab extends StatelessWidget {
  const ControlsTab({super.key, required this.state});

  final VehicleReady state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        PrimaryControls(state: state),
        LightModeCard(
          mode: state.vehicle.lightMode,
          isPending: state.isPending(VehicleAction.lights),
          onChanged: context.read<VehicleCubit>().setLightMode,
        ),
      ],
    );
  }
}
