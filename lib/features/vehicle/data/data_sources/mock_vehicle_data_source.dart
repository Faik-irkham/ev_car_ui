import 'vehicle_data_source.dart';

/// Data contoh selama API belum tersedia. Bukan data mobil sungguhan.
class MockVehicleDataSource implements VehicleDataSource {
  MockVehicleDataSource({this.latency = const Duration(milliseconds: 600)});

  final Duration latency;

  Map<String, dynamic> _vehicle = const {
    'info': {
      'name': 'Mobil Contoh',
      'plate_number': 'B 1234 XYZ',
      'vin': 'CONTOH00000000001',
      'model_year': 2026,
      'color_name': 'Putih',
    },
    'battery': {
      'level_percent': 72,
      'health_percent': 97,
      'range_km': 352,
      'is_plugged_in': false,
    },
    'brake_pads': {'front_percent': 70, 'rear_percent': 82},
    'is_locked': true,
    'is_hood_open': false,
    'is_climate_on': false,
    'is_alarm_on': true,
    'light_mode': 'auto',
    'cabin_temperature_celsius': 24,
    'tire_pressure_bar': 2.4,
    'parked_distance_meters': 12,
  };

  @override
  Future<Map<String, dynamic>> fetchVehicle() async {
    await Future<void>.delayed(latency);
    return _vehicle;
  }

  @override
  Future<Map<String, dynamic>> updateVehicle(
    Map<String, dynamic> changes,
  ) async {
    await Future<void>.delayed(latency);
    return _vehicle = {..._vehicle, ...changes};
  }
}
