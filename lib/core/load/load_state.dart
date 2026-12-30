import 'package:equatable/equatable.dart';

import '../error/failure.dart';

sealed class LoadState<T> extends Equatable {
  const LoadState();

  @override
  List<Object?> get props => [];
}

final class LoadInProgress<T> extends LoadState<T> {
  const LoadInProgress();
}

/// Data belum pernah berhasil dimuat.
final class LoadFailed<T> extends LoadState<T> {
  const LoadFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}

final class LoadSuccess<T> extends LoadState<T> {
  const LoadSuccess(this.data, {this.isStale = false});

  final T data;

  /// Muat ulang terakhir gagal, jadi [data] berasal dari sebelumnya.
  final bool isStale;

  @override
  List<Object?> get props => [data, isStale];
}
