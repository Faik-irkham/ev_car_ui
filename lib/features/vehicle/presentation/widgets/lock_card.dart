import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/state_fade.dart';
import '../../../../core/widgets/surface_card.dart';

class LockCard extends StatelessWidget {
  const LockCard({
    super.key,
    required this.isLocked,
    required this.isPending,
    required this.onToggle,
  });

  final bool isLocked;
  final bool isPending;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StateFade(
                stateKey: isLocked,
                child: Icon(
                  isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                  color: isLocked ? colors.primary : colors.onSurface,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Text(
                  isLocked ? 'Mobil terkunci' : 'Mobil tidak terkunci',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          FilledButton.tonal(
            onPressed: isPending ? null : onToggle,
            child: Text(switch ((isPending, isLocked)) {
              (true, _) => 'Mengirim',
              (_, true) => 'Buka kunci',
              (_, false) => 'Kunci',
            }),
          ),
        ],
      ),
    );
  }
}
