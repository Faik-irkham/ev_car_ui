import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/vehicle_cubit.dart';
import '../cubit/vehicle_state.dart';

/// Memberi tahu pengguna saat perintah ke mobil gagal, di tab mana pun.
class VehicleFailureListener extends StatelessWidget {
  const VehicleFailureListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<VehicleCubit, VehicleState>(
      listenWhen: (previous, current) =>
          _failedAction(current) != null &&
          _failedAction(previous) != _failedAction(current),
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(_message(_failedAction(state)!))),
          );
      },
      child: child,
    );
  }

  static VehicleAction? _failedAction(VehicleState state) =>
      state is VehicleReady ? state.failedAction : null;

  static String _message(VehicleAction action) => switch (action) {
    VehicleAction.refresh =>
      'Data gagal diperbarui. Yang tampil adalah status terakhir.',
    VehicleAction.lock => 'Kunci mobil gagal diubah. Statusnya masih sama.',
    VehicleAction.climate => 'AC gagal diubah. Statusnya masih sama.',
    VehicleAction.alarm => 'Alarm gagal diubah. Statusnya masih sama.',
    VehicleAction.hood => 'Kap gagal digerakkan. Statusnya masih sama.',
    VehicleAction.lights => 'Lampu gagal diubah. Statusnya masih sama.',
  };
}
