import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';
import 'vehicle_state.dart';

class VehicleCubit extends Cubit<VehicleState> {
  VehicleCubit(this._repository) : super(const VehicleLoading()) {
    _subscription = _repository.watchVehicle().listen(_onVehicleChanged);
  }

  final VehicleRepository _repository;
  late final StreamSubscription<Vehicle> _subscription;

  /// Memuat pertama kali, atau mencoba lagi setelah gagal.
  Future<void> load() async {
    emit(const VehicleLoading());
    try {
      await _repository.refresh();
    } on Failure catch (failure) {
      if (!isClosed && state is VehicleLoading) {
        emit(VehicleLoadFailed(failure));
      }
    }
  }

  Future<void> refresh() => switch (state) {
    VehicleReady() => _perform(
      VehicleAction.refresh,
      (_) => _repository.refresh(),
    ),
    VehicleLoadFailed() => load(),
    VehicleLoading() => Future.value(),
  };

  Future<void> toggleLock() => _perform(
    VehicleAction.lock,
    (vehicle) => _repository.setLocked(!vehicle.isLocked),
  );

  /// Aman dipanggil setelah menunggu konfirmasi, karena tidak bergantung pada
  /// status saat tombol ditekan.
  Future<void> unlock() =>
      _perform(VehicleAction.lock, (_) => _repository.setLocked(false));

  Future<void> toggleClimate() => _perform(
    VehicleAction.climate,
    (vehicle) => _repository.setClimateOn(!vehicle.isClimateOn),
  );

  Future<void> toggleAlarm() => _perform(
    VehicleAction.alarm,
    (vehicle) => _repository.setAlarmOn(!vehicle.isAlarmOn),
  );

  Future<void> toggleHood() => _perform(
    VehicleAction.hood,
    (vehicle) => _repository.setHoodOpen(!vehicle.isHoodOpen),
  );

  Future<void> setLightMode(LightMode mode) =>
      _perform(VehicleAction.lights, (_) => _repository.setLightMode(mode));

  /// Perintah yang sama diabaikan selama yang sebelumnya belum selesai.
  Future<void> _perform(
    VehicleAction action,
    Future<void> Function(Vehicle vehicle) request,
  ) async {
    final current = state;
    if (current is! VehicleReady || current.isPending(action)) return;
    emit(VehicleReady(current.vehicle, pending: {...current.pending, action}));

    VehicleAction? failedAction;
    try {
      await request(current.vehicle);
    } on Failure {
      failedAction = action;
    }

    final latest = state;
    if (isClosed || latest is! VehicleReady) return;
    emit(
      VehicleReady(
        latest.vehicle,
        pending: latest.pending.difference({action}),
        failedAction: failedAction ?? latest.failedAction,
      ),
    );
  }

  void _onVehicleChanged(Vehicle vehicle) {
    emit(switch (state) {
      VehicleReady(:final pending, :final failedAction) => VehicleReady(
        vehicle,
        pending: pending,
        failedAction: failedAction,
      ),
      _ => VehicleReady(vehicle),
    });
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
