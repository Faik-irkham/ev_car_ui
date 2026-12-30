import 'package:ev_car_ui/core/error/failure.dart';
import 'package:ev_car_ui/core/load/load_cubit.dart';
import 'package:ev_car_ui/core/load/load_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _NumberCubit extends LoadCubit<int> {
  _NumberCubit(super.fetch);
}

void main() {
  test('gagal, lalu berhasil setelah dicoba lagi', () async {
    var isOnline = false;
    final cubit = _NumberCubit(
      () async => isOnline ? 1 : throw const ConnectionFailure(),
    );
    addTearDown(cubit.close);

    await cubit.load();
    expect(cubit.state, const LoadFailed<int>(ConnectionFailure()));

    isOnline = true;
    await cubit.load();
    expect(cubit.state, const LoadSuccess(1));
  });

  test('muat ulang gagal menandai data lama setiap kali', () async {
    var isOnline = true;
    final cubit = _NumberCubit(
      () async => isOnline ? 1 : throw const ConnectionFailure(),
    );
    addTearDown(cubit.close);
    await cubit.load();

    isOnline = false;
    final states = expectLater(
      cubit.stream,
      emitsInOrder(const [
        LoadSuccess(1, isStale: true),
        LoadSuccess(1),
        LoadSuccess(1, isStale: true),
      ]),
    );
    await cubit.load();
    await cubit.load();
    await states;
  });
}
