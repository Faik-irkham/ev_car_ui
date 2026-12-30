import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/adaptive_pair.dart';
import '../../../../core/widgets/copy_button.dart';
import '../../../../core/widgets/labeled_value.dart';
import '../../../../core/widgets/lane_gauge.dart';
import '../../../vehicle/domain/entities/vehicle.dart';

/// Identitas mobil dan kesehatan baterainya.
class VehicleDetails extends StatelessWidget {
  const VehicleDetails({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final info = vehicle.info;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _BatteryHealth(percent: vehicle.battery.healthPercent),
        const Divider(height: 1),
        _CopyableValue(label: 'Nomor pelat', value: info.plateNumber),
        _CopyableValue(label: 'Nomor rangka', value: info.vin),
        AdaptivePair(
          first: LabeledValue(label: 'Tahun', value: '${info.modelYear}'),
          second: LabeledValue(label: 'Warna', value: info.colorName),
        ),
      ],
    );
  }
}

class _CopyableValue extends StatelessWidget {
  const _CopyableValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: LabeledValue(label: label, value: value),
        ),
        const SizedBox(width: AppSpacing.sm),
        CopyButton(label: label, value: value),
      ],
    );
  }
}

class _BatteryHealth extends StatelessWidget {
  const _BatteryHealth({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Kesehatan baterai', style: theme.textTheme.titleMedium),
        Text(
          '$percent% dari kapasitas saat baru',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LaneGauge(
          percent: percent,
          segments: 25,
          height: 12,
          color: theme.colorScheme.onSurface,
        ),
      ],
    );
  }
}
