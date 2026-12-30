import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/surface_card.dart';

class SwitchCard extends StatelessWidget {
  const SwitchCard({
    super.key,
    required this.icon,
    required this.label,
    required this.isOn,
    required this.isPending,
    required this.onToggle,
  });

  final IconData icon;
  final String label;
  final bool isOn;
  final bool isPending;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return MergeSemantics(
      child: SurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: isOn ? colors.primary : colors.onSurface),
                Switch.adaptive(
                  value: isOn,
                  onChanged: isPending ? null : (_) => onToggle(),
                  activeTrackColor: colors.primary,
                  activeThumbColor: colors.onPrimary,
                  inactiveTrackColor: colors.outline,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(label, style: theme.textTheme.titleMedium),
            Text(
              isPending
                  ? 'Mengirim'
                  : isOn
                  ? 'Menyala'
                  : 'Mati',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
