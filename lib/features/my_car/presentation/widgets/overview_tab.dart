import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/adaptive_pair.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/lane_gauge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../vehicle/domain/entities/vehicle.dart';
import 'labeled_value.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key, required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final info = vehicle.info;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        SurfaceCard(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              _CopyableValue(label: 'Nomor pelat', value: info.plateNumber),
              _CopyableValue(label: 'Nomor rangka', value: info.vin),
              AdaptivePair(
                first: LabeledValue(label: 'Tahun', value: '${info.modelYear}'),
                second: LabeledValue(label: 'Warna', value: info.colorName),
              ),
            ],
          ),
        ),
        _BatteryHealthCard(percent: vehicle.battery.healthPercent),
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
        CircleIconButton(
          icon: Icons.copy_rounded,
          label: 'Salin ${label.toLowerCase()}',
          onPressed: () => _copy(context),
        ),
      ],
    );
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: value));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label disalin.')));
  }
}

class _BatteryHealthCard extends StatelessWidget {
  const _BatteryHealthCard({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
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
      ),
    );
  }
}
