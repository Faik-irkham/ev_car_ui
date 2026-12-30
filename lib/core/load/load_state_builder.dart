import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../error/failure.dart';
import '../widgets/state_fade.dart';
import '../widgets/status_card.dart';
import 'load_cubit.dart';
import 'load_state.dart';

/// Menangani keadaan memuat dan gagal dari sebuah [LoadCubit]. [builder]
/// hanya dipanggil saat datanya tersedia.
class LoadStateBuilder<C extends LoadCubit<T>, T> extends StatelessWidget {
  const LoadStateBuilder({
    super.key,
    required this.title,
    required this.loadingMessage,
    required this.builder,
  });

  final String title;
  final String loadingMessage;
  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<C, LoadState<T>>(
      listenWhen: (_, current) => current is LoadSuccess<T> && current.isStale,
      listener: (context, _) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Data gagal diperbarui. Yang tampil adalah data terakhir.',
            ),
          ),
        ),
      builder: (context, state) => StateFade(
        stateKey: state.runtimeType,
        child: switch (state) {
          LoadInProgress() => StatusCard(
            isLoading: true,
            title: title,
            message: loadingMessage,
          ),
          LoadFailed(:final failure) => StatusCard(
            title: '$title tidak tersedia',
            message: switch (failure) {
              ConnectionFailure() =>
                'Data tidak bisa diambil. Periksa koneksi internet ponsel, '
                    'lalu coba lagi.',
              InvalidDataFailure() =>
                'Data yang diterima tidak bisa dibaca. Coba lagi sebentar '
                    'lagi.',
            },
            onRetry: context.read<C>().load,
          ),
          LoadSuccess(:final data) => builder(context, data),
        },
      ),
    );
  }
}
