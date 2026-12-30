import 'package:equatable/equatable.dart';

import 'battery_status.dart';
import 'brake_pads.dart';
import 'vehicle_info.dart';

enum LightMode { off, auto, on }

class Vehicle extends Equatable {
  const Vehicle({
    required this.info,
    required this.battery,
    required this.brakePads,
    required this.isLocked,
    required this.isHoodOpen,
    required this.isClimateOn,
    required this.isAlarmOn,
    required this.lightMode,
    required this.cabinTemperatureCelsius,
    required this.tirePressureBar,
    required this.parkedDistanceMeters,
  });

  final VehicleInfo info;
  final BatteryStatus battery;
  final BrakePads brakePads;
  final bool isLocked;
  final bool isHoodOpen;
  final bool isClimateOn;
  final bool isAlarmOn;
  final LightMode lightMode;
  final double cabinTemperatureCelsius;
  final double tirePressureBar;

  /// Jarak dari ponsel ke mobil yang sedang diparkir.
  final double parkedDistanceMeters;

  @override
  List<Object?> get props => [
    info,
    battery,
    brakePads,
    isLocked,
    isHoodOpen,
    isClimateOn,
    isAlarmOn,
    lightMode,
    cabinTemperatureCelsius,
    tirePressureBar,
    parkedDistanceMeters,
  ];
}
