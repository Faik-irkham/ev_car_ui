import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../vehicle/presentation/cubit/vehicle_cubit.dart';
import '../../../vehicle/presentation/widgets/vehicle_state_builder.dart';
import '../widgets/my_car_tabs.dart';
import '../widgets/vehicle_diagram.dart';

class MyCarPage extends StatelessWidget {
  const MyCarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      onRefresh: context.read<VehicleCubit>().refresh,
      children: [
        VehicleStateBuilder(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  state.vehicle.info.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              VehicleDiagram(
                vehicle: state.vehicle,
                pressureUnit: context.select(
                  (SettingsCubit settings) => settings.state.pressureUnit,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              MyCarTabs(state: state),
            ],
          ),
        ),
      ],
    );
  }
}
