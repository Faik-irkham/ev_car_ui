import 'dart:async';

import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/vehicle/data/repositories/vehicle_repository_impl.dart';
import 'package:ev_car_ui/features/vehicle/presentation/cubit/vehicle_cubit.dart';
import 'package:ev_car_ui/features/vehicle/presentation/cubit/vehicle_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeVehicleDataSource source;
  late VehicleCubit cubit;

  setUp(() {
    source = FakeVehicleDataSource();
    cubit = VehicleCubit(VehicleRepositoryImpl(source));
    addTearDown(cubit.close);
  });

  VehicleReady ready() => cubit.state as VehicleReady;

  test('gagal memuat, lalu berhasil setelah dicoba lagi', () async {
    source.failure = const ConnectionFailure();
    await cubit.load();
    expect(cubit.state, const VehicleLoadFailed(ConnectionFailure()));

    source.failure = null;
    await cubit.refresh();
    expect(cubit.state, isA<VehicleReady>());
  });

  test('kunci baru berubah setelah mobil mengonfirmasi', () async {
    await cubit.load();
    source.gate = Completer();

    final toggle = cubit.toggleLock();
    expect(ready().vehicle.isLocked, isTrue);
    expect(ready().isPending(VehicleAction.lock), isTrue);

    source.gate!.complete();
    await toggle;
    expect(ready().vehicle.isLocked, isFalse);
    expect(ready().pending, isEmpty);
  });

  test('ketukan ganda hanya mengirim satu perintah', () async {
    await cubit.load();
    await Future.wait([cubit.toggleLock(), cubit.toggleLock()]);

    expect(source.updateCount, 1);
    expect(ready().vehicle.isLocked, isFalse);
  });

  test('perintah berbeda bisa menunggu bersamaan', () async {
    await cubit.load();
    source.gate = Completer();
    final both = Future.wait([cubit.toggleClimate(), cubit.toggleAlarm()]);
    expect(ready().pending, {VehicleAction.climate, VehicleAction.alarm});

    source.gate!.complete();
    await both;
    expect(ready().vehicle.isClimateOn, isTrue);
    expect(ready().vehicle.isAlarmOn, isFalse);
    expect(ready().pending, isEmpty);
  });

  test('perintah gagal dilaporkan dan status dipertahankan', () async {
    await cubit.load();
    source.failure = const ConnectionFailure();
    await cubit.toggleLock();

    expect(ready().failedAction, VehicleAction.lock);
    expect(ready().vehicle.isLocked, isTrue);

    source.failure = null;
    await cubit.toggleLock();
    expect(ready().failedAction, isNull);
  });
}
