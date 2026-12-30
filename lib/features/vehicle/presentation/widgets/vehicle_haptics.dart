import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/vehicle.dart';
import '../cubit/vehicle_cubit.dart';
import '../cubit/vehicle_state.dart';

/// Bergetar saat mobil mengonfirmasi perintah, jadi hasilnya terasa tanpa
/// harus melihat layar.
class VehicleHaptics extends StatelessWidget {
  const VehicleHaptics({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<VehicleCubit, VehicleState>(
      listenWhen: (previous, current) =>
          previous is VehicleReady &&
          current is VehicleReady &&
          _controlsOf(previous.vehicle) != _controlsOf(current.vehicle),
      listener: (_, _) => HapticFeedback.mediumImpact(),
      child: child,
    );
  }

  static (bool, bool, bool, bool, LightMode) _controlsOf(Vehicle vehicle) => (
    vehicle.isLocked,
    vehicle.isClimateOn,
    vehicle.isAlarmOn,
    vehicle.isHoodOpen,
    vehicle.lightMode,
  );
}
