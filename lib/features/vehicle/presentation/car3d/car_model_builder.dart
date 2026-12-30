import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'car_model.dart';

/// Memuat mobil 3D sekali, dan memakai [unavailable] kalau perangkat tidak
/// bisa merendernya.
class CarModelBuilder extends StatefulWidget {
  const CarModelBuilder({
    super.key,
    required this.loading,
    required this.unavailable,
    required this.builder,
  });

  final Widget loading;
  final Widget unavailable;
  final Widget Function(BuildContext context, CarModel model) builder;

  @override
  State<CarModelBuilder> createState() => _CarModelBuilderState();
}

class _CarModelBuilderState extends State<CarModelBuilder> {
  late final Future<CarModel?> _model = context.read<CarModelLoader>()();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _model,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState != ConnectionState.done;
        // Tanpa pudaran: mobilnya sendiri yang bergerak masuk.
        return switch (snapshot.data) {
          _ when isLoading => widget.loading,
          final model? => widget.builder(context, model),
          null => widget.unavailable,
        };
      },
    );
  }
}

/// Menjaga tempat mobil selama modelnya dimuat, supaya isi di bawahnya tidak
/// bergeser.
class CarStageLoading extends StatelessWidget {
  const CarStageLoading({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: const Alignment(0, 0.4),
      child: Text(
        'Memuat mobil 3D',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
