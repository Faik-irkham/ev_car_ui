import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'router/app_router.dart';

class KelanaApp extends StatefulWidget {
  const KelanaApp({super.key, this.router});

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
    return MaterialApp.router(
      title: 'Kelana',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      locale: const Locale('id'),
      supportedLocales: const [Locale('id')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
    );
  }
}
