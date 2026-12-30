import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/features/trip/data/repositories/trip_repository_impl.dart';
import 'package:ev_car_ui/features/trip/presentation/cubit/last_trip_cubit.dart';
import 'package:ev_car_ui/features/trip/presentation/cubit/last_trip_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fakes.dart';

void main() {
  late FakeTripDataSource source;
  late LastTripCubit cubit;

  setUp(() {
    source = FakeTripDataSource();
    cubit = LastTripCubit(TripRepositoryImpl(source));
    addTearDown(cubit.close);
  });

  test('kosong bila belum ada perjalanan', () async {
    source.isEmpty = true;
    await cubit.load();
    expect(cubit.state, const LastTripEmpty());
  });

  test('gagal memuat pertama kali', () async {
    source.failure = const ConnectionFailure();
    await cubit.load();
    expect(cubit.state, const LastTripLoadFailed(ConnectionFailure()));
  });

  test('perjalanan tetap tampil saat muat ulang gagal', () async {
    await cubit.load();
    final before = cubit.state;
    expect(before, isA<LastTripReady>());

    source.failure = const ConnectionFailure();
    await cubit.load();
    expect(cubit.state, before);
  });
}
