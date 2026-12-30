import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/adaptive_pair.dart';
import '../../../vehicle/presentation/widgets/primary_controls.dart';
import '../../../vehicle/presentation/widgets/vehicle_state_builder.dart';
import 'brake_pads_card.dart';
import 'parking_card.dart';
import 'range_overview.dart';

class VehicleSection extends StatelessWidget {
  const VehicleSection({super.key});

  @override
  Widget build(BuildContext context) {
    return VehicleStateBuilder(
      builder: (context, state) {
        final vehicle = state.vehicle;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RangeOverview(info: vehicle.info, battery: vehicle.battery),
            const SizedBox(height: AppSpacing.xl),
            PrimaryControls(state: state),
            const SizedBox(height: AppSpacing.xl),
            AdaptivePair(
              first: ParkingCard(distanceMeters: vehicle.parkedDistanceMeters),
              second: BrakePadsCard(brakePads: vehicle.brakePads),
            ),
          ],
        );
      },
    );
  }
}
