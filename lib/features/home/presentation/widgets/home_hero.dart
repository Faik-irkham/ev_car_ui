import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/large_text.dart';
import '../../../../core/widgets/page_header.dart';
import '../../../vehicle/domain/entities/vehicle.dart';
import '../../../vehicle/presentation/car3d/car_model_builder.dart';
import '../../../vehicle/presentation/car3d/car_stage.dart';
import '../../../vehicle/presentation/car3d/night_road.dart';
import 'battery_summary.dart';
import 'range_headline.dart';

/// Pembuka Beranda: mobil di jalan malam, dengan sisa jaraknya berdiri besar
/// di belakangnya. Mobilnya bisa diputar, dan ketukannya membuka tab Mobil.
class HomeHero extends StatelessWidget {
  const HomeHero({super.key, required this.vehicle});

  static const _carCenterY = 0.66;
  static const _numberShare = 0.27;
  static const _carHeightWithLargeText = 260.0;

  final Vehicle vehicle;

  static double _heightOf(BuildContext context) =>
      (MediaQuery.sizeOf(context).height * 0.66).clamp(430, 600);

  @override
  Widget build(BuildContext context) {
    return CarModelBuilder(
      loading: _onRoad(context, (_) => const CarStageLoading()),
      unavailable: _withoutCar(context),
      builder: (context, model) => _onRoad(
        context,
        (centerY) => CarStage(
          model: model,
          vehicle: vehicle,
          centerY: centerY,
          arrives: true,
          tapHint: 'membuka tab Mobil',
          onTap: (_) {
            HapticFeedback.selectionClick();
            context.go(AppRoutes.myCar);
          },
        ),
      ),
    );
  }

  Widget _onRoad(BuildContext context, Widget Function(double centerY) car) {
    if (usesLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _top(context),
          SizedBox(
            height: _carHeightWithLargeText,
            child: NightRoad(horizon: 0.4, child: car(0.5)),
          ),
          _bottom,
        ],
      );
    }
    return SizedBox(
      height: _heightOf(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NightRoad(
            horizon: _carCenterY - 0.1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Align(alignment: Alignment.topLeft, child: _top(context)),
                car(_carCenterY),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: IgnorePointer(child: _bottom),
          ),
        ],
      ),
    );
  }

  Widget _withoutCar(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _top(context),
      const SizedBox(height: AppSpacing.lg),
      _bottom,
    ],
  );

  Widget _top(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.md,
      MediaQuery.paddingOf(context).top + AppSpacing.md,
      AppSpacing.md,
      0,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(),
        const SizedBox(height: AppSpacing.lg),
        RangeHeadline(
          info: vehicle.info,
          rangeKm: vehicle.battery.rangeKm,
          numberHeight: _heightOf(context) * _numberShare,
        ),
      ],
    ),
  );

  Widget get _bottom => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
    child: BatterySummary(battery: vehicle.battery),
  );
}
