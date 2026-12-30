import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/load/load_state_builder.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_page.dart';
import '../../domain/entities/service_record.dart';
import '../../domain/entities/vehicle_document.dart';
import '../cubit/documents_cubit.dart';
import '../cubit/service_history_cubit.dart';
import '../widgets/documents_section.dart';
import '../widgets/service_history_section.dart';

class DocumentsPage extends StatelessWidget {
  const DocumentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      onRefresh: () => Future.wait([
        context.read<DocumentsCubit>().load(),
        context.read<ServiceHistoryCubit>().load(),
      ]),
      children: [
        LoadStateBuilder<DocumentsCubit, List<VehicleDocument>>(
          title: 'Dokumen mobil',
          loadingMessage: 'Mengambil dokumen dan masa berlakunya.',
          builder: (context, documents) =>
              DocumentsSection(documents: documents, today: DateTime.now()),
        ),
        const SizedBox(height: AppSpacing.xl),
        LoadStateBuilder<ServiceHistoryCubit, List<ServiceRecord>>(
          title: 'Riwayat servis',
          loadingMessage: 'Mengambil catatan servis.',
          builder: (context, records) =>
              ServiceHistorySection(records: records),
        ),
      ],
    );
  }
}
