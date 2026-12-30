import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import 'page_header.dart';

/// Kerangka halaman tab: header merek dan isi yang tidak tertutup navbar.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.children, this.hero, this.onRefresh});

  final List<Widget> children;

  /// Pembuka selebar layar sampai ke balik status bar. Memuat [PageHeader]
  /// sendiri.
  final Widget? hero;

  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: insets.bottom + AppSpacing.md),
      children: [
        hero ??
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                insets.top + AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xl,
              ),
              child: const PageHeader(),
            ),
        for (final child in children)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: child,
          ),
      ],
    );
    return switch (onRefresh) {
      null => list,
      final onRefresh => RefreshIndicator.adaptive(
        onRefresh: onRefresh,
        edgeOffset: insets.top,
        child: list,
      ),
    };
  }
}
