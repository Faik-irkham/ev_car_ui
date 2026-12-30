import 'package:go_router/go_router.dart';

import '../../features/account/presentation/pages/account_page.dart';
import '../../features/documents/presentation/pages/documents_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/my_car/presentation/pages/my_car_page.dart';
import '../shell/app_shell.dart';
import '../shell/not_found_page.dart';
import 'app_routes.dart';

/// Urutan branch harus sama dengan urutan tab di [AppShell].
GoRouter createAppRouter({String initialLocation = AppRoutes.home}) {
  return GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (_, _) => const NotFoundPage(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (_, _) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.myCar,
                builder: (_, _) => const MyCarPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.documents,
                builder: (_, _) => const DocumentsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (_, _) => const AccountPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
