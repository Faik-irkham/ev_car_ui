import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/repositories/trip_repository.dart';
import 'last_trip_state.dart';

class LastTripCubit extends Cubit<LastTripState> {
  LastTripCubit(this._repository) : super(const LastTripLoading());

  final TripRepository _repository;

  /// Perjalanan yang sudah tampil dipertahankan selama memuat ulang, juga
  /// ketika muat ulangnya gagal.
  Future<void> load() async {
    if (state is! LastTripReady) emit(const LastTripLoading());
    try {
      final trip = await _repository.fetchLastTrip();
      if (isClosed) return;
      emit(trip == null ? const LastTripEmpty() : LastTripReady(trip));
    } on Failure catch (failure) {
      if (isClosed || state is LastTripReady) return;
      emit(LastTripLoadFailed(failure));
    }
  }
}
