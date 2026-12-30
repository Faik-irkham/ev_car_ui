import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_nav_bar.dart';
import '../../features/vehicle/presentation/widgets/vehicle_failure_listener.dart';
import '../../features/vehicle/presentation/widgets/vehicle_haptics.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    AppNavItem(icon: Icons.home_rounded, label: 'Beranda'),
    AppNavItem(icon: Icons.directions_car_rounded, label: 'Mobil'),
    AppNavItem(icon: Icons.description_rounded, label: 'Dokumen'),
    AppNavItem(icon: Icons.person_rounded, label: 'Akun'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Konten bergulir di belakang navbar yang mengambang.
      extendBody: true,
      body: VehicleFailureListener(
        child: VehicleHaptics(child: navigationShell),
      ),
      bottomNavigationBar: AppNavBar(
        items: _items,
        currentIndex: navigationShell.currentIndex,
        onSelected: (index) => navigationShell.goBranch(
          index,
          // Mengetuk tab yang sedang aktif kembali ke halaman awalnya.
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
