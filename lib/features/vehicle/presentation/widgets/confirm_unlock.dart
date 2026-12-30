import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/entities/vehicle.dart';
import '../cubit/vehicle_cubit.dart';

/// Mengunci langsung. Membuka kunci bertanya dulu kalau pengaturannya aktif.
Future<void> toggleLockWithConfirmation(
  BuildContext context,
  Vehicle vehicle,
) async {
  final cubit = context.read<VehicleCubit>();
  final needsConfirmation =
      vehicle.isLocked && context.read<SettingsCubit>().state.confirmUnlock;
  if (!needsConfirmation) return cubit.toggleLock();
  if (await _confirmUnlock(context)) await cubit.unlock();
}

Future<bool> _confirmUnlock(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Buka kunci mobil?'),
      content: const Text('Siapa pun di dekat mobil bisa membuka pintunya.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Buka kunci'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
