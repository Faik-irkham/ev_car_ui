import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/coming_soon_page.dart';

class DocumentsPage extends StatelessWidget {
  const DocumentsPage({super.key});

  // TODO: isi halaman di luar cakupan versi pertama.
  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Dokumen',
      description: 'STNK, asuransi, dan riwayat servis akan tersimpan di sini.',
    );
  }
}
