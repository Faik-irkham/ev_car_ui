import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/large_text.dart';

/// Halaman dengan panggung selebar layar di atas dan lembar kontrol di
/// bawahnya. Hanya isi lembarnya yang bergulir, jadi panggungnya selalu
/// terlihat.
class StagePage extends StatelessWidget {
  const StagePage({
    super.key,
    required this.stage,
    required this.stageHeight,
    required this.sheetHeader,
    required this.children,
    required this.onRefresh,
  });

  /// Bagian bawah panggung yang tertutup lembar.
  static const sheetOverlap = AppRadius.sheet;
  static const _minHeightForPinned = 640.0;

  final Widget stage;
  final double stageHeight;

  /// Tetap terlihat di atas lembar.
  final Widget sheetHeader;

  final List<Widget> children;
  final RefreshCallback onRefresh;

  /// Di layar pendek atau saat teks diperbesar, seluruh halaman bergulir
  /// supaya kontrolnya tetap punya ruang.
  static bool canPin(BuildContext context) =>
      MediaQuery.sizeOf(context).height >= _minHeightForPinned &&
      !usesLargeText(context);

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final bottom = insets.bottom + AppSpacing.md;
    if (!canPin(context)) {
      return RefreshIndicator.adaptive(
        onRefresh: onRefresh,
        edgeOffset: insets.top,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            stage,
            _Sheet(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [sheetHeader, ...children],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: stageHeight,
          child: stage,
        ),
        Positioned.fill(
          top: stageHeight - sheetOverlap,
          child: _Sheet(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    0,
                  ),
                  child: sheetHeader,
                ),
                Expanded(
                  child: RefreshIndicator.adaptive(
                    onRefresh: onRefresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        bottom,
                      ),
                      children: children,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.sheet),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
