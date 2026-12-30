import '../../domain/entities/battery_status.dart';
import '../../domain/entities/brake_pads.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_info.dart';

/// Melempar [FormatException] bila ada field yang hilang atau salah tipe.
Vehicle vehicleFromJson(Map<String, dynamic> json) {
  if (json case {
    'info': final Map<String, dynamic> info,
    'battery': final Map<String, dynamic> battery,
    'brake_pads': final Map<String, dynamic> brakePads,
    'is_locked': final bool isLocked,
    'is_hood_open': final bool isHoodOpen,
    'is_climate_on': final bool isClimateOn,
    'is_alarm_on': final bool isAlarmOn,
    'light_mode': final String lightMode,
    'cabin_temperature_celsius': final num cabinTemperature,
    'tire_pressure_bar': final num tirePressure,
    'parked_distance_meters': final num parkedDistance,
  }) {
    return Vehicle(
      info: _infoFromJson(info),
      battery: _batteryFromJson(battery),
      brakePads: _brakePadsFromJson(brakePads),
      isLocked: isLocked,
      isHoodOpen: isHoodOpen,
      isClimateOn: isClimateOn,
      isAlarmOn: isAlarmOn,
      lightMode:
          LightMode.values.asNameMap()[lightMode] ??
          (throw FormatException('light_mode tidak dikenal', lightMode)),
      cabinTemperatureCelsius: cabinTemperature.toDouble(),
      tirePressureBar: tirePressure.toDouble(),
      parkedDistanceMeters: parkedDistance.toDouble(),
    );
  }
  throw const FormatException('Data mobil tidak lengkap');
}

VehicleInfo _infoFromJson(Map<String, dynamic> json) {
  if (json case {
    'name': final String name,
    'plate_number': final String plateNumber,
    'vin': final String vin,
    'model_year': final int modelYear,
    'color_name': final String colorName,
  }) {
    return VehicleInfo(
      name: name,
      plateNumber: plateNumber,
      vin: vin,
      modelYear: modelYear,
      colorName: colorName,
    );
  }
  throw const FormatException('Identitas mobil tidak lengkap');
}

BatteryStatus _batteryFromJson(Map<String, dynamic> json) {
  if (json case {
    'level_percent': final int levelPercent,
    'health_percent': final int healthPercent,
    'range_km': final int rangeKm,
    'is_plugged_in': final bool isPluggedIn,
  }) {
    return BatteryStatus(
      levelPercent: levelPercent,
      healthPercent: healthPercent,
      rangeKm: rangeKm,
      isPluggedIn: isPluggedIn,
    );
  }
  throw const FormatException('Data baterai tidak lengkap');
}

BrakePads _brakePadsFromJson(Map<String, dynamic> json) {
  if (json case {
    'front_percent': final int frontPercent,
    'rear_percent': final int rearPercent,
  }) {
    return BrakePads(frontPercent: frontPercent, rearPercent: rearPercent);
  }
  throw const FormatException('Data kampas rem tidak lengkap');
}
