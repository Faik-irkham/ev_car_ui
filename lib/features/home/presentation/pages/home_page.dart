import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/coming_soon_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // TODO: ganti dengan isi Beranda pada tahap 3.
  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Beranda',
      description: 'Ringkasan baterai, lokasi parkir, dan perjalanan terakhir akan tampil di sini.',
    );
  }
}
