import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/lane_gauge.dart';
import '../../../vehicle/domain/entities/battery_status.dart';

/// Isi baterai sebagai deretan marka jalan.
class BatterySummary extends StatelessWidget {
  const BatterySummary({super.key, required this.battery});

  final BatteryStatus battery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.md,
          children: [
            Text(
              'Baterai ${battery.levelPercent}%',
              style: theme.textTheme.labelLarge,
            ),
            Text(
              battery.isPluggedIn ? 'Pengisi daya terhubung' : 'Tidak dicolok',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        LaneGauge(
          percent: battery.levelPercent,
          segments: 25,
          height: 8,
          color: theme.colorScheme.primary,
        ),
      ],
    );
  }
}
