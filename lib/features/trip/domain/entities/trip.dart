import 'package:equatable/equatable.dart';

import 'geo_point.dart';

class Trip extends Equatable {
  const Trip({
    required this.startedAt,
    required this.duration,
    required this.originName,
    required this.destinationName,
    required this.distanceKm,
    required this.consumptionWhPerKm,
    required this.batteryUsedPercent,
    required this.route,
  });

  final DateTime startedAt;
  final Duration duration;
  final String originName;
  final String destinationName;
  final double distanceKm;
  final int consumptionWhPerKm;
  final int batteryUsedPercent;

  /// Titik rute berurutan dari asal ke tujuan.
  final List<GeoPoint> route;

  @override
  List<Object?> get props => [
    startedAt,
    duration,
    originName,
    destinationName,
    distanceKm,
    consumptionWhPerKm,
    batteryUsedPercent,
    route,
  ];
}
