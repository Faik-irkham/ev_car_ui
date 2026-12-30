import 'trip_data_source.dart';

/// Data contoh selama API belum tersedia. Bukan perjalanan sungguhan.
class MockTripDataSource implements TripDataSource {
  const MockTripDataSource({this.latency = const Duration(milliseconds: 600)});

  final Duration latency;

  @override
  Future<Map<String, dynamic>?> fetchLastTrip() async {
    await Future<void>.delayed(latency);
    return const {
      'started_at': '2026-12-29T17:40:00+07:00',
      'duration_seconds': 2040,
      'origin_name': 'Kantor',
      'destination_name': 'Rumah',
      'distance_km': 10.2,
      'consumption_wh_per_km': 164,
      'battery_used_percent': 3,
      'route': [
        [-6.2297, 106.8300],
        [-6.2270, 106.8210],
        [-6.2190, 106.8165],
        [-6.2165, 106.8060],
        [-6.2215, 106.7985],
        [-6.2140, 106.7890],
        [-6.2060, 106.7830],
        [-6.2045, 106.7720],
      ],
    };
  }
}
