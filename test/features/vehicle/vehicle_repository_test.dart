import 'dart:async';

import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/vehicle/data/data_sources/mock_vehicle_data_source.dart';
import 'package:ev_car_ui/features/vehicle/data/data_sources/vehicle_data_source.dart';
import 'package:ev_car_ui/features/vehicle/data/repositories/vehicle_repository_impl.dart';
import 'package:ev_car_ui/features/vehicle/domain/entities/vehicle.dart';
import 'package:flutter_test/flutter_test.dart';

/// Setiap permintaan menunggu sampai test menyelesaikannya.
class _ManualDataSource implements VehicleDataSource {
  final requests = <Completer<Map<String, dynamic>>>[];

  @override
  Future<Map<String, dynamic>> fetchVehicle() => _next();

  @override
  Future<Map<String, dynamic>> updateVehicle(Map<String, dynamic> changes) =>
      _next();

  Future<Map<String, dynamic>> _next() {
    final request = Completer<Map<String, dynamic>>();
    requests.add(request);
    return request.future;
  }
}

void main() {
  late Map<String, dynamic> json;

  setUp(() async {
    json = await MockVehicleDataSource(latency: Duration.zero).fetchVehicle();
  });

  group('dengan data mock', () {
    late VehicleRepositoryImpl repository;

    setUp(() {
      repository = VehicleRepositoryImpl(
        MockVehicleDataSource(latency: Duration.zero),
      );
      addTearDown(repository.dispose);
    });

    test('refresh mengirim status mobil', () async {
      final first = repository.watchVehicle().first;
      await repository.refresh();

      final vehicle = await first;
      expect(vehicle.battery.levelPercent, 72);
      expect(vehicle.lightMode, LightMode.auto);
      expect(vehicle.isLocked, isTrue);
    });

    test('perubahan sampai ke semua pendengar', () async {
      await repository.refresh();
      final home = expectLater(
        repository.watchVehicle().map((v) => v.isLocked),
        emitsInOrder([true, false]),
      );
      final myCar = expectLater(
        repository.watchVehicle().map((v) => v.isLocked),
        emitsInOrder([true, false]),
      );

      await repository.setLocked(false);
      await Future.wait([home, myCar]);
    });

    test('setiap kontrol hanya mengubah bagiannya', () async {
      await repository.refresh();
      final before = await repository.watchVehicle().first;

      await repository.setClimateOn(true);
      await repository.setAlarmOn(false);
      await repository.setLightMode(LightMode.on);

      final after = await repository.watchVehicle().first;
      expect(after.isClimateOn, isTrue);
      expect(after.isAlarmOn, isFalse);
      expect(after.lightMode, LightMode.on);
      expect(after.isLocked, before.isLocked);
      expect(after.battery, before.battery);
    });

    test('status yang sama tidak dikirim ulang', () async {
      final received = <Vehicle>[];
      final subscription = repository.watchVehicle().listen(received.add);
      addTearDown(subscription.cancel);

      await repository.refresh();
      await repository.refresh();
      await pumpEventQueue();

      expect(received, hasLength(1));
    });
  });

  group('ketika bermasalah', () {
    late _ManualDataSource dataSource;
    late VehicleRepositoryImpl repository;

    setUp(() {
      dataSource = _ManualDataSource();
      repository = VehicleRepositoryImpl(dataSource);
    });

    Future<void> load() async {
      final refresh = repository.refresh();
      await pumpEventQueue();
      dataSource.requests.last.complete(json);
      await refresh;
    }

    test('perintah gagal tidak mengubah status dan antrean lanjut', () async {
      await load();

      final failed = expectLater(
        repository.setLocked(false),
        throwsA(isA<ConnectionFailure>()),
      );
      final next = repository.setClimateOn(true);
      await pumpEventQueue();
      dataSource.requests[1].completeError(const ConnectionFailure());
      await failed;
      expect((await repository.watchVehicle().first).isLocked, isTrue);

      await pumpEventQueue();
      dataSource.requests[2].complete({...json, 'is_climate_on': true});
      await next;
      expect((await repository.watchVehicle().first).isClimateOn, isTrue);
    });

    test('permintaan dikirim satu per satu', () async {
      final first = repository.setLocked(false);
      final second = repository.setLocked(true);
      await pumpEventQueue();
      expect(dataSource.requests, hasLength(1));

      dataSource.requests[0].complete({...json, 'is_locked': false});
      await first;
      await pumpEventQueue();
      expect(dataSource.requests, hasLength(2));

      dataSource.requests[1].complete(json);
      await second;
      expect((await repository.watchVehicle().first).isLocked, isTrue);
    });

    test('data rusak menjadi InvalidDataFailure', () async {
      for (final broken in [
        <String, dynamic>{},
        {...json, 'light_mode': 'disko'},
        {...json, 'battery': <String, dynamic>{}},
        {...json, 'info': <String, dynamic>{}},
        {...json, 'brake_pads': <String, dynamic>{}},
      ]) {
        final result = expectLater(
          repository.refresh(),
          throwsA(isA<InvalidDataFailure>()),
        );
        await pumpEventQueue();
        dataSource.requests.last.complete(broken);
        await result;
      }
    });

    test('respons setelah dispose diabaikan', () async {
      final refresh = repository.refresh();
      await pumpEventQueue();
      await repository.dispose();
      dataSource.requests.last.complete(json);

      await expectLater(refresh, completes);
    });
  });
}
