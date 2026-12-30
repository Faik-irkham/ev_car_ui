import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Langit malam di belakang panggung. Cakrawalanya sedikit terang supaya
/// bentuk mobil terbaca, dan tepi bawahnya menyatu dengan halaman.
class NightRoad extends StatelessWidget {
  const NightRoad({super.key, required this.horizon, required this.child});

  /// Letak cakrawala, 0 di atas sampai 1 di bawah.
  final double horizon;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final clear = AppColors.background.withValues(alpha: 0);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            AppColors.background,
            AppColors.nightHorizon,
            AppColors.background,
          ],
          stops: [horizon * 0.35, horizon, horizon + (1 - horizon) * 0.5],
        ),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [clear, AppColors.background],
            stops: const [0.8, 1],
          ),
        ),
        child: child,
      ),
    );
  }
}
