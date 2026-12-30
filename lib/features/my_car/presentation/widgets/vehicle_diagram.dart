import 'package:material_ui/material_ui.dart';

import '../../../../core/format/number_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/large_text.dart';
import '../../../../core/widgets/adaptive_pair.dart';
import '../../../../core/widgets/labeled_value.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/pressure_text.dart';
import '../../../vehicle/domain/entities/vehicle.dart';
import '../../../vehicle/presentation/widgets/light_mode_label.dart';
import 'car_illustration.dart';

/// Mobil tampak atas dengan status tiap bagian di kiri dan kanannya.
class VehicleDiagram extends StatelessWidget {
  const VehicleDiagram({
    super.key,
    required this.vehicle,
    required this.pressureUnit,
  });

  static const _carWidth = 156.0;

  final Vehicle vehicle;
  final PressureUnit pressureUnit;

  @override
  Widget build(BuildContext context) {
    final left = [
      ('Lampu', vehicle.lightMode.label),
      ('Kabin', '${formatNumber(vehicle.cabinTemperatureCelsius)} °C'),
      ('Ban', formatPressure(vehicle.tirePressureBar, pressureUnit)),
    ];
    final right = [
      ('Kap depan', vehicle.isHoodOpen ? 'Terbuka' : 'Tertutup'),
      ('Pintu', vehicle.isLocked ? 'Terkunci' : 'Tidak terkunci'),
      ('Daya', vehicle.battery.isPluggedIn ? 'Dicolok' : 'Tidak dicolok'),
    ];
    final car = CarIllustration(
      areLightsOn: vehicle.lightMode == LightMode.on,
      isHoodOpen: vehicle.isHoodOpen,
    );

    if (usesLargeText(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Center(
            child: SizedBox(width: _carWidth, child: car),
          ),
          for (final (index, (label, value)) in left.indexed)
            AdaptivePair(
              first: LabeledValue(label: label, value: value),
              second: LabeledValue(
                label: right[index].$1,
                value: right[index].$2,
              ),
            ),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _StatusColumn(entries: left)),
          SizedBox(width: _carWidth, child: car),
          Expanded(child: _StatusColumn(entries: right, alignEnd: true)),
        ],
      ),
    );
  }
}

class _StatusColumn extends StatelessWidget {
  const _StatusColumn({required this.entries, this.alignEnd = false});

  final List<(String, String)> entries;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          for (final (label, value) in entries)
            LabeledValue(label: label, value: value, alignEnd: alignEnd),
        ],
      ),
    );
  }
}
