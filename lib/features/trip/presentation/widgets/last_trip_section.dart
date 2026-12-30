import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/widgets/state_fade.dart';
import '../../../../core/widgets/status_card.dart';
import '../cubit/last_trip_cubit.dart';
import '../cubit/last_trip_state.dart';
import 'last_trip_card.dart';

class LastTripSection extends StatelessWidget {
  const LastTripSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LastTripCubit, LastTripState>(
      builder: (context, state) => StateFade(
        stateKey: state.runtimeType,
        child: switch (state) {
          LastTripLoading() => const StatusCard(
            isLoading: true,
            title: 'Perjalanan terakhir',
            message: 'Mengambil catatan perjalanan.',
          ),
          LastTripEmpty() => const StatusCard(
            title: 'Belum ada perjalanan',
            message: 'Rute dan konsumsi baterai muncul setelah mobil dipakai.',
          ),
          LastTripLoadFailed(:final failure) => StatusCard(
            title: 'Perjalanan terakhir tidak tersedia',
            message: switch (failure) {
              ConnectionFailure() =>
                'Catatan tidak bisa diambil. Periksa koneksi internet ponsel, '
                    'lalu coba lagi.',
              InvalidDataFailure() =>
                'Catatan yang diterima tidak bisa dibaca. Coba lagi sebentar '
                    'lagi.',
            },
            onRetry: context.read<LastTripCubit>().load,
          ),
          LastTripReady(:final trip) => LastTripCard(trip: trip),
        },
      ),
    );
  }
}
