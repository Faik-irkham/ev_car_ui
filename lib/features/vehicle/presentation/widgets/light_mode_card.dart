import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/large_text.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/vehicle.dart';
import 'light_mode_label.dart';

class LightModeCard extends StatelessWidget {
  const LightModeCard({
    super.key,
    required this.mode,
    required this.isPending,
    required this.onChanged,
  });

  final LightMode mode;
  final bool isPending;
  final ValueChanged<LightMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Lampu depan', style: theme.textTheme.titleMedium),
          Text(
            isPending
                ? 'Mengirim'
                : switch (mode) {
                    LightMode.off => 'Tidak akan menyala sendiri',
                    LightMode.auto => 'Menyala sendiri saat gelap',
                    LightMode.on => 'Menyala terus',
                  },
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<LightMode>(
            showSelectedIcon: false,
            direction: usesLargeText(context) ? Axis.vertical : Axis.horizontal,
            segments: [
              for (final option in LightMode.values)
                ButtonSegment(
                  value: option,
                  // Mengecil sedikit di layar sempit agar kata tidak terpotong.
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(option.label),
                  ),
                ),
            ],
            selected: {mode},
            onSelectionChanged: isPending
                ? null
                : (selection) => onChanged(selection.single),
          ),
        ],
      ),
    );
  }
}
