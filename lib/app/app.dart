import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/account/presentation/cubit/profile_cubit.dart';
import '../features/document/presentation/cubit/documents_cubit.dart';
import '../features/document/presentation/cubit/service_history_cubit.dart';
import '../features/settings/presentation/cubit/settings_cubit.dart';
import '../features/trip/presentation/cubit/last_trip_cubit.dart';
import '../features/vehicle/presentation/car3d/car_model.dart';
import '../features/vehicle/presentation/cubit/vehicle_cubit.dart';
import 'di/app_dependencies.dart';
import 'router/app_router.dart';

class KelanaApp extends StatefulWidget {
  const KelanaApp({super.key, required this.dependencies, this.router});

  final AppDependencies dependencies;

  /// Diisi oleh test untuk memulai dari rute tertentu.
  final GoRouter? router;

  @override
  State<KelanaApp> createState() => _KelanaAppState();
}

class _KelanaAppState extends State<KelanaApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dependencies = widget.dependencies;
    // Setiap cubit baru dibuat, dan datanya baru dimuat, saat pertama dipakai.
    return MultiBlocProvider(
      providers: [
        RepositoryProvider<CarModelLoader>.value(
          value: dependencies.loadCarModel,
        ),
        BlocProvider(
          create: (_) => SettingsCubit(dependencies.settingsRepository),
        ),
        BlocProvider(
          create: (_) => VehicleCubit(dependencies.vehicleRepository)..load(),
        ),
        BlocProvider(
          create: (_) => LastTripCubit(dependencies.tripRepository)..load(),
        ),
        BlocProvider(
          create: (_) =>
              DocumentsCubit(dependencies.documentRepository)..load(),
        ),
        BlocProvider(
          create: (_) =>
              ServiceHistoryCubit(dependencies.documentRepository)..load(),
        ),
        BlocProvider(
          create: (_) => ProfileCubit(dependencies.accountRepository)..load(),
        ),
      ],
      child: MaterialApp.router(
        title: 'Kelana',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        locale: const Locale('id'),
        supportedLocales: const [Locale('id')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: _router,
      ),
    );
  }
}
