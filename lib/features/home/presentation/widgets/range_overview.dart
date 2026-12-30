import 'package:material_ui/material_ui.dart';

import '../../../../core/format/number_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/lane_gauge.dart';
import '../../../vehicle/domain/entities/battery_status.dart';
import '../../../vehicle/domain/entities/vehicle_info.dart';

/// Titik fokus Beranda: seberapa jauh mobil masih bisa berjalan.
class RangeOverview extends StatelessWidget {
  const RangeOverview({super.key, required this.info, required this.battery});

  final VehicleInfo info;
  final BatteryStatus battery;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(info.name, style: theme.textTheme.titleMedium),
        ),
        Text(info.plateNumber, style: secondary),
        const SizedBox(height: AppSpacing.lg),
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${formatNumber(battery.rangeKm)} km',
                  style: theme.textTheme.displayLarge,
                ),
              ),
              Text('perkiraan jarak tersisa', style: secondary),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        LaneGauge(
          percent: battery.levelPercent,
          segments: 25,
          height: 32,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: AppSpacing.sm),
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
              style: secondary,
            ),
          ],
        ),
      ],
    );
  }
}
