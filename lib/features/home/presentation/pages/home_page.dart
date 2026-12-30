import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../trip/presentation/cubit/last_trip_cubit.dart';
import '../../../trip/presentation/widgets/last_trip_section.dart';
import '../../../vehicle/presentation/cubit/vehicle_cubit.dart';
import '../widgets/vehicle_section.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      onRefresh: () => Future.wait([
        context.read<VehicleCubit>().refresh(),
        context.read<LastTripCubit>().load(),
      ]),
      children: const [
        VehicleSection(),
        SizedBox(height: AppSpacing.xl),
        LastTripSection(),
      ],
    );
  }
}
