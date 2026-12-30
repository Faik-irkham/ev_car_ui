import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/failure.dart';
import 'load_state.dart';

/// Memuat satu jenis data yang hanya dibaca.
abstract class LoadCubit<T> extends Cubit<LoadState<T>> {
  LoadCubit(this._fetch) : super(LoadInProgress<T>());

  final Future<T> Function() _fetch;

  /// Data yang sudah tampil dipertahankan selama memuat ulang, juga ketika
  /// muat ulangnya gagal.
  Future<void> load() async {
    emit(switch (state) {
      LoadSuccess(:final data) => LoadSuccess(data),
      _ => LoadInProgress<T>(),
    });
    try {
      final data = await _fetch();
      if (!isClosed) emit(LoadSuccess(data));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(switch (state) {
        LoadSuccess(:final data) => LoadSuccess(data, isStale: true),
        _ => LoadFailed<T>(failure),
      });
    }
  }
}
