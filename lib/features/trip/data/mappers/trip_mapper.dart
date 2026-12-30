import '../../domain/entities/geo_point.dart';
import '../../domain/entities/trip.dart';

/// Melempar [FormatException] bila ada field yang hilang atau salah tipe.
Trip tripFromJson(Map<String, dynamic> json) {
  if (json case {
    'started_at': final String startedAt,
    'duration_seconds': final int durationSeconds,
    'origin_name': final String originName,
    'destination_name': final String destinationName,
    'distance_km': final num distanceKm,
    'consumption_wh_per_km': final int consumptionWhPerKm,
    'battery_used_percent': final int batteryUsedPercent,
    'route': final List<dynamic> route,
  }) {
    return Trip(
      startedAt: DateTime.parse(startedAt),
      duration: Duration(seconds: durationSeconds),
      originName: originName,
      destinationName: destinationName,
      distanceKm: distanceKm.toDouble(),
      consumptionWhPerKm: consumptionWhPerKm,
      batteryUsedPercent: batteryUsedPercent,
      route: [for (final point in route) _pointFromJson(point)],
    );
  }
  throw const FormatException('Data perjalanan tidak lengkap');
}

GeoPoint _pointFromJson(Object? json) => switch (json) {
  [final num latitude, final num longitude] => GeoPoint(
    latitude.toDouble(),
    longitude.toDouble(),
  ),
  _ => throw const FormatException('Titik rute tidak valid'),
};
