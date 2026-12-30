import 'package:material_ui/material_ui.dart';

import '../../../../core/format/number_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../vehicle/domain/entities/vehicle_info.dart';

/// Titik fokus Beranda: seberapa jauh mobil masih bisa berjalan.
class RangeHeadline extends StatelessWidget {
  const RangeHeadline({
    super.key,
    required this.info,
    required this.rangeKm,
    required this.numberHeight,
  });

  final VehicleInfo info;
  final int rangeKm;
  final double numberHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          children: [
            Semantics(
              header: true,
              child: Text(info.name, style: theme.textTheme.titleMedium),
            ),
            Text(info.plateNumber, style: secondary),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Perkiraan jarak tersisa', style: secondary),
              SizedBox(
                height: numberHeight,
                child: FittedBox(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sudah sebesar layar, jadi tidak ikut diperbesar.
                      Text(
                        formatNumber(rangeKm),
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.displayLarge,
                      ),
                      // Di atas, karena kaki angkanya tertutup mobil.
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppSpacing.md,
                          top: AppSpacing.md,
                        ),
                        child: Text(
                          'km',
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.headlineMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
