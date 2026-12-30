import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/large_text.dart';
import '../../../../core/widgets/lane_mark.dart';
import '../../../vehicle/presentation/car3d/car_part.dart';

/// Pilihan bagian mobil beserta statusnya. Mengetuk yang sedang terpilih
/// melepaskannya.
class CarPartBar extends StatelessWidget {
  const CarPartBar({
    super.key,
    required this.statuses,
    required this.selected,
    required this.onSelected,
  });

  static const _narrowWidth = 360;

  final Map<CarPart, String> statuses;
  final CarPart? selected;
  final ValueChanged<CarPart?> onSelected;

  @override
  Widget build(BuildContext context) {
    final columns = usesLargeText(context)
        ? 2
        : MediaQuery.sizeOf(context).width < _narrowWidth
        ? 3
        : statuses.length;
    final cells = [
      for (final MapEntry(key: part, value: status) in statuses.entries)
        _PartButton(
          part: part,
          status: status,
          isSelected: part == selected,
          onTap: () => onSelected(part == selected ? null : part),
        ),
    ];
    return Column(
      children: [
        for (var start = 0; start < cells.length; start += columns)
          Row(
            children: [
              for (final cell in cells.skip(start).take(columns))
                Expanded(child: cell),
            ],
          ),
      ],
    );
  }
}

class _PartButton extends StatelessWidget {
  const _PartButton({
    required this.part,
    required this.status,
    required this.isSelected,
    required this.onTap,
  });

  final CarPart part;
  final String status;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: Material(
          color: isSelected ? colors.surfaceContainerHigh : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.control),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                if (isSelected) const LaneMark(width: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 14,
                  ),
                  child: Column(
                    children: [
                      Text(
                        part.label,
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          status,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
