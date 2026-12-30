import 'package:material_ui/material_ui.dart';

import '../../../../core/load/load_state_builder.dart';
import '../../../../core/widgets/status_card.dart';
import '../../domain/entities/trip.dart';
import '../cubit/last_trip_cubit.dart';
import 'last_trip_card.dart';

class LastTripSection extends StatelessWidget {
  const LastTripSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LoadStateBuilder<LastTripCubit, Trip?>(
      title: 'Perjalanan terakhir',
      loadingMessage: 'Mengambil catatan perjalanan.',
      builder: (context, trip) => trip == null
          ? const StatusCard(
              title: 'Belum ada perjalanan',
              message:
                  'Rute dan konsumsi baterai muncul setelah mobil dipakai.',
            )
          : LastTripCard(trip: trip),
    );
  }
}
