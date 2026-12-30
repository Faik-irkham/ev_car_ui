import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/vehicle.dart';

enum VehicleAction { refresh, lock, climate, alarm, lights, hood }

sealed class VehicleState extends Equatable {
  const VehicleState();

  @override
  List<Object?> get props => [];
}

final class VehicleLoading extends VehicleState {
  const VehicleLoading();
}

/// Status mobil belum pernah berhasil dimuat.
final class VehicleLoadFailed extends VehicleState {
  const VehicleLoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class VehicleReady extends VehicleState {
  const VehicleReady(
    this.vehicle, {
    this.pending = const {},
    this.failedAction,
  });

  final Vehicle vehicle;

  /// Perintah yang sudah dikirim dan belum dikonfirmasi mobil.
  final Set<VehicleAction> pending;

  /// Perintah terakhir yang gagal. Kembali `null` saat perintah baru dikirim.
  final VehicleAction? failedAction;

  bool isPending(VehicleAction action) => pending.contains(action);

  @override
  List<Object?> get props => [vehicle, pending, failedAction];
}
