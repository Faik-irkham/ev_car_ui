import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/large_text.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../../core/widgets/stage_page.dart';
import '../../../vehicle/domain/entities/vehicle.dart';
import '../../../vehicle/presentation/car3d/car_model_builder.dart';
import '../../../vehicle/presentation/car3d/car_part.dart';
import '../../../vehicle/presentation/car3d/car_stage.dart';
import '../../../vehicle/presentation/car3d/night_road.dart';
import '../../../vehicle/presentation/widgets/car_illustration.dart';

/// Mobil di jalan malam dengan titik sentuh pada bagian-bagiannya.
class CarShowcase extends StatelessWidget {
  const CarShowcase({
    super.key,
    required this.vehicle,
    required this.selected,
    required this.onSelected,
  });

  static const _carCenterY = 0.66;
  static const _carHeightWithLargeText = 280.0;

  final Vehicle vehicle;
  final CarPart? selected;
  final ValueChanged<CarPart?> onSelected;

  /// Lebih pendek di layar pendek, supaya kontrol di bawahnya tetap terlihat.
  static double heightOf(BuildContext context) =>
      (MediaQuery.sizeOf(context).height * 0.5).clamp(320, 450);

  @override
  Widget build(BuildContext context) {
    final title = Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        MediaQuery.paddingOf(context).top + AppSpacing.md,
        AppSpacing.md,
        0,
      ),
      child: _Title(
        name: vehicle.info.name,
        onReset: selected == null ? null : () => onSelected(null),
      ),
    );
    if (usesLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          SizedBox(
            height: _carHeightWithLargeText,
            child: NightRoad(horizon: 0.4, child: _car(0.5)),
          ),
        ],
      );
    }
    return SizedBox(
      height: heightOf(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NightRoad(horizon: _carCenterY - 0.12, child: _car(_carCenterY)),
          Align(alignment: Alignment.topLeft, child: title),
        ],
      ),
    );
  }

  Widget _car(double centerY) => CarModelBuilder(
    loading: const CarStageLoading(),
    unavailable: _Illustration(vehicle: vehicle),
    builder: (context, model) => CarStage(
      model: model,
      vehicle: vehicle,
      centerY: centerY,
      focus: selected,
      showsHotspots: true,
      onTap: onSelected,
      tapHint: selected == null ? null : 'melihat seluruh mobil',
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title({required this.name, required this.onReset});

  final String name;

  /// Null saat seluruh mobil sudah terlihat.
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(),
        const SizedBox(height: AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: IgnorePointer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(name, style: theme.textTheme.headlineMedium),
                    ),
                    Text(
                      'Pilih bagian mobil untuk mengaturnya',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (onReset != null)
              CircleIconButton(
                icon: Icons.zoom_out_map_rounded,
                label: 'Lihat seluruh mobil',
                onPressed: onReset,
              ),
          ],
        ),
      ],
    );
  }
}

/// Pengganti di perangkat yang tidak bisa merender 3D.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.vehicle});

  static const _height = 170.0;

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: const EdgeInsets.only(
          bottom: StagePage.sheetOverlap + AppSpacing.sm,
        ),
        child: SizedBox(
          height: _height,
          child: CarIllustration(
            areLightsOn: vehicle.lightMode == LightMode.on,
            isHoodOpen: vehicle.isHoodOpen,
          ),
        ),
      ),
    );
  }
}
