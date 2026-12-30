import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/trip/data/data_sources/mock_trip_data_source.dart';
import 'package:ev_car_ui/features/trip/data/data_sources/trip_data_source.dart';
import 'package:ev_car_ui/features/trip/data/repositories/trip_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

class _StubDataSource implements TripDataSource {
  const _StubDataSource(this.respond);

  final Map<String, dynamic>? Function() respond;

  @override
  Future<Map<String, dynamic>?> fetchLastTrip() async => respond();
}

void main() {
  const mock = MockTripDataSource(latency: Duration.zero);

  test('membaca perjalanan terakhir', () async {
    final trip = await const TripRepositoryImpl(mock).fetchLastTrip();

    expect(trip?.distanceKm, 10.2);
    expect(trip?.duration, const Duration(minutes: 34));
    expect(trip?.startedAt.toUtc(), DateTime.utc(2026, 12, 29, 10, 40));
    expect(trip?.route, hasLength(8));
  });

  test('null bila belum ada perjalanan', () async {
    final repository = TripRepositoryImpl(_StubDataSource(() => null));
    expect(await repository.fetchLastTrip(), isNull);
  });

  test('data rusak menjadi InvalidDataFailure', () async {
    final json = (await mock.fetchLastTrip())!;
    for (final broken in [
      <String, dynamic>{},
      {...json, 'started_at': 'kemarin'},
      {
        ...json,
        'route': [
          [1],
        ],
      },
    ]) {
      await expectLater(
        TripRepositoryImpl(_StubDataSource(() => broken)).fetchLastTrip(),
        throwsA(isA<InvalidDataFailure>()),
      );
    }
  });

  test('gangguan koneksi diteruskan', () async {
    final repository = TripRepositoryImpl(
      _StubDataSource(() => throw const ConnectionFailure()),
    );
    await expectLater(
      repository.fetchLastTrip(),
      throwsA(isA<ConnectionFailure>()),
    );
  });
}
