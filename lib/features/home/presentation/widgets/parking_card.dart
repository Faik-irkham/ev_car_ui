import 'package:material_ui/material_ui.dart';

import '../../../../core/format/number_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/surface_card.dart';

class ParkingCard extends StatelessWidget {
  const ParkingCard({super.key, required this.distanceMeters});

  final double distanceMeters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Parkir', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          Text(
            distanceMeters < 1000
                ? '${distanceMeters.round()} m'
                : '${formatNumber(distanceMeters / 1000)} km',
            style: theme.textTheme.headlineMedium,
          ),
          Text(
            'dari ponsel ini',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
