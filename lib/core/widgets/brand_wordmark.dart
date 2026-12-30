import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';
import 'lane_mark.dart';

/// Penanda sementara berupa teks sampai logo final tersedia.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LaneMark(),
        const SizedBox(width: AppSpacing.sm),
        Text('Kelana', style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}
