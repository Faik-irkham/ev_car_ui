import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/lane_gauge.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../vehicle/domain/entities/brake_pads.dart';

class BrakePadsCard extends StatelessWidget {
  const BrakePadsCard({super.key, required this.brakePads});

  final BrakePads brakePads;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kampas rem', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
          _Pad(label: 'Depan', percent: brakePads.frontPercent),
          const SizedBox(height: AppSpacing.md),
          _Pad(label: 'Belakang', percent: brakePads.rearPercent),
        ],
      ),
    );
  }
}

class _Pad extends StatelessWidget {
  const _Pad({required this.label, required this.percent});

  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Text('$percent%', style: theme.textTheme.labelLarge),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LaneGauge(
          percent: percent,
          segments: 10,
          height: 6,
          color: theme.colorScheme.onSurface,
        ),
      ],
    );
  }
}
