import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/widgets/state_fade.dart';
import '../../../../core/widgets/status_card.dart';
import '../cubit/vehicle_cubit.dart';
import '../cubit/vehicle_state.dart';

/// Menangani keadaan memuat dan gagal. [builder] hanya dipanggil saat status
/// mobil tersedia.
class VehicleStateBuilder extends StatelessWidget {
  const VehicleStateBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, VehicleReady state) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VehicleCubit, VehicleState>(
      builder: (context, state) => StateFade(
        stateKey: state.runtimeType,
        child: switch (state) {
          VehicleLoading() => const StatusCard(
            isLoading: true,
            title: 'Menghubungi mobil',
            message: 'Mengambil status baterai dan kunci.',
          ),
          VehicleLoadFailed(:final failure) => StatusCard(
            title: 'Status mobil tidak tersedia',
            message: switch (failure) {
              ConnectionFailure() =>
                'Mobil tidak bisa dihubungi. Periksa koneksi internet ponsel, '
                    'lalu coba lagi.',
              InvalidDataFailure() =>
                'Mobil mengirim data yang tidak bisa dibaca. Coba lagi sebentar '
                    'lagi.',
            },
            onRetry: context.read<VehicleCubit>().load,
          ),
          VehicleReady() => builder(context, state),
        },
      ),
    );
  }
}
