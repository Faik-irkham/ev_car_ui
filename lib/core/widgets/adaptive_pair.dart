import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import '../theme/large_text.dart';

/// Dua widget berdampingan yang menjadi bertumpuk saat teks diperbesar.
class AdaptivePair extends StatelessWidget {
  const AdaptivePair({super.key, required this.first, required this.second});

  static const _gap = AppSpacing.md;

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    if (usesLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [first, second],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _gap,
        children: [
          Expanded(child: first),
          Expanded(child: second),
        ],
      ),
    );
  }
}
