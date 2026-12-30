import 'package:equatable/equatable.dart';

class BatteryStatus extends Equatable {
  const BatteryStatus({
    required this.levelPercent,
    required this.healthPercent,
    required this.rangeKm,
    required this.isPluggedIn,
  });

  final int levelPercent;
  final int healthPercent;
  final int rangeKm;
  final bool isPluggedIn;

  @override
  List<Object?> get props => [
    levelPercent,
    healthPercent,
    rangeKm,
    isPluggedIn,
  ];
}
