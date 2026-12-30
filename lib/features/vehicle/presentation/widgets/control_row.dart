import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/large_text.dart';

/// Status satu bagian mobil, dengan kontrolnya di kanan.
class ControlRow extends StatelessWidget {
  const ControlRow({
    super.key,
    required this.title,
    required this.status,
    this.control,
  });

  final String title;
  final String status;
  final Widget? control;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        Text(
          status,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: usesLargeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [text, ?control],
            )
          : Row(
              spacing: AppSpacing.md,
              children: [
                Expanded(child: text),
                ?control,
              ],
            ),
    );
  }
}
