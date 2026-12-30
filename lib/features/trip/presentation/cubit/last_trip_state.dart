import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/trip.dart';

sealed class LastTripState extends Equatable {
  const LastTripState();

  @override
  List<Object?> get props => [];
}

final class LastTripLoading extends LastTripState {
  const LastTripLoading();
}

final class LastTripLoadFailed extends LastTripState {
  const LastTripLoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

/// Mobil belum pernah dipakai.
final class LastTripEmpty extends LastTripState {
  const LastTripEmpty();
}

final class LastTripReady extends LastTripState {
  const LastTripReady(this.trip);

  final Trip trip;

  @override
  List<Object?> get props => [trip];
}
