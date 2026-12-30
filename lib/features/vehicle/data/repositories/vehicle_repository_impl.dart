import 'dart:async';

import '../../../../core/error/failure.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../data_sources/vehicle_data_source.dart';
import '../mappers/vehicle_mapper.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  VehicleRepositoryImpl(this._dataSource);

  final VehicleDataSource _dataSource;
  // Sinkron agar pendengar menerima status baru sebelum Future perintahnya
  // selesai, sesuai kontrak VehicleRepository.
  final _changes = StreamController<Vehicle>.broadcast(sync: true);
  Vehicle? _latest;
  Future<void> _queue = Future.value();

  @override
  Stream<Vehicle> watchVehicle() => Stream.multi((listener) {
    if (_latest case final latest?) listener.add(latest);
    final subscription = _changes.stream.listen(
      listener.addSync,
      onDone: listener.close,
    );
    listener.onCancel = subscription.cancel;
  });

  @override
  Future<void> refresh() => _enqueue(_dataSource.fetchVehicle);

  @override
  Future<void> setLocked(bool locked) => _update({'is_locked': locked});

  @override
  Future<void> setClimateOn(bool on) => _update({'is_climate_on': on});

  @override
  Future<void> setAlarmOn(bool on) => _update({'is_alarm_on': on});

  @override
  Future<void> setHoodOpen(bool open) => _update({'is_hood_open': open});

  @override
  Future<void> setLightMode(LightMode mode) =>
      _update({'light_mode': mode.name});

  Future<void> dispose() => _changes.close();

  Future<void> _update(Map<String, dynamic> changes) =>
      _enqueue(() => _dataSource.updateVehicle(changes));

  /// Setiap respons berisi status lengkap. Permintaan dijalankan berurutan
  /// agar respons lama yang datang terlambat tidak menimpa status terbaru.
  Future<void> _enqueue(Future<Map<String, dynamic>> Function() request) {
    final result = _queue.then((_) => _run(request));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> _run(Future<Map<String, dynamic>> Function() request) async {
    final Vehicle vehicle;
    try {
      vehicle = vehicleFromJson(await request());
    } on FormatException catch (error) {
      throw InvalidDataFailure(error.message);
    }
    if (_changes.isClosed || vehicle == _latest) return;
    _latest = vehicle;
    _changes.add(vehicle);
  }
}
