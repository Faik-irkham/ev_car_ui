import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/app_dimens.dart';
import 'brand_wordmark.dart';

/// Merek di kiri, dan penanda data contoh di kanan.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        children: [
          const BrandWordmark(),
          if (AppConfig.usesSampleData)
            Text(
              'Data contoh',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
