import 'package:material_ui/material_ui.dart';

import '../config/app_config.dart';
import '../theme/app_dimens.dart';
import 'brand_wordmark.dart';

/// Kerangka halaman tab: header merek dan isi yang tidak tertutup navbar.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.children, this.onRefresh});

  final List<Widget> children;
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        insets.top + AppSpacing.md,
        AppSpacing.md,
        insets.bottom + AppSpacing.md,
      ),
      children: [
        const Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            BrandWordmark(),
            if (AppConfig.usesSampleData) _SampleDataLabel(),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        ...children,
      ],
    );
    if (onRefresh case final onRefresh?) {
      return RefreshIndicator.adaptive(
        onRefresh: onRefresh,
        edgeOffset: insets.top,
        child: list,
      );
    }
    return list;
  }
}

class _SampleDataLabel extends StatelessWidget {
  const _SampleDataLabel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'Data contoh',
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
