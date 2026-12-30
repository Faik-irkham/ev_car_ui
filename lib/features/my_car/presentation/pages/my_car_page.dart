import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/coming_soon_page.dart';

class MyCarPage extends StatelessWidget {
  const MyCarPage({super.key});

  // TODO: ganti dengan isi Mobil saya pada tahap 4.
  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Mobil saya',
      description: 'Status dan kontrol mobil akan tampil di sini.',
    );
  }
}
