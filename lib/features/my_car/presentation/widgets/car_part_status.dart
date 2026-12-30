import '../../../../core/format/number_text.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/pressure_text.dart';
import '../../../vehicle/domain/entities/vehicle.dart';
import '../../../vehicle/presentation/car3d/car_part.dart';
import '../../../vehicle/presentation/widgets/light_mode_label.dart';

extension CarPartStatus on CarPart {
  /// Status singkat bagian ini, untuk bilah pilihan.
  String statusOf(Vehicle vehicle, PressureUnit pressureUnit) => switch (this) {
    CarPart.lights => vehicle.lightMode.label,
    CarPart.cabin => '${formatNumber(vehicle.cabinTemperatureCelsius)} °C',
    CarPart.tires => formatPressure(vehicle.tirePressureBar, pressureUnit),
    CarPart.hood => vehicle.isHoodOpen ? 'Terbuka' : 'Tertutup',
    CarPart.doors => vehicle.isLocked ? 'Terkunci' : 'Terbuka',
    CarPart.power => '${vehicle.battery.levelPercent}%',
  };
}
