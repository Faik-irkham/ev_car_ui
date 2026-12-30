import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/coming_soon_page.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  // TODO: isi halaman di luar cakupan versi pertama.
  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Akun',
      description: 'Profil dan pengaturan aplikasi akan tampil di sini.',
    );
  }
}
