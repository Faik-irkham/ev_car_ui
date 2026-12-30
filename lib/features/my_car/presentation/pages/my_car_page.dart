import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/stage_page.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../vehicle/presentation/car3d/car_part.dart';
import '../../../vehicle/presentation/cubit/vehicle_cubit.dart';
import '../../../vehicle/presentation/cubit/vehicle_state.dart';
import '../../../vehicle/presentation/widgets/vehicle_state_builder.dart';
import '../widgets/car_part_bar.dart';
import '../widgets/car_part_controls.dart';
import '../widgets/car_part_status.dart';
import '../widgets/car_showcase.dart';
import '../widgets/vehicle_details.dart';

class MyCarPage extends StatefulWidget {
  const MyCarPage({super.key});

  @override
  State<MyCarPage> createState() => _MyCarPageState();
}

class _MyCarPageState extends State<MyCarPage> {
  CarPart? _selected;

  void _select(CarPart? part) {
    if (part == _selected) return;
    HapticFeedback.selectionClick();
    setState(() => _selected = part);
    _revealControls();
  }

  /// Kontrol bagian yang baru dipilih berada paling atas di bawah mobil.
  void _revealControls() {
    final scroll = PrimaryScrollController.maybeOf(context);
    if (scroll == null || !scroll.hasClients || !StagePage.canPin(context)) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) return scroll.jumpTo(0);
    scroll.animateTo(
      0,
      duration: AppMotion.stateChange,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<VehicleCubit>();
    final pressureUnit = context.select(
      (SettingsCubit settings) => settings.state.pressureUnit,
    );
    final state = cubit.state;
    if (state is! VehicleReady) {
      return AppPage(
        onRefresh: cubit.refresh,
        children: [VehicleStateBuilder(builder: (_, _) => const SizedBox())],
      );
    }
    final vehicle = state.vehicle;
    return StagePage(
      onRefresh: cubit.refresh,
      stageHeight: CarShowcase.heightOf(context),
      stage: CarShowcase(
        vehicle: vehicle,
        selected: _selected,
        onSelected: _select,
      ),
      sheetHeader: CarPartBar(
        statuses: {
          for (final part in CarPart.values)
            part: part.statusOf(vehicle, pressureUnit),
        },
        selected: _selected,
        onSelected: _select,
      ),
      children: [
        CarPartControls(
          part: _selected,
          state: state,
          pressureUnit: pressureUnit,
        ),
        const Divider(height: 1),
        const SizedBox(height: AppSpacing.md),
        VehicleDetails(vehicle: vehicle),
      ],
    );
  }
}
