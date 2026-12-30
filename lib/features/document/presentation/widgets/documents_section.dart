import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/copy_button.dart';
import '../../../../core/widgets/status_card.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/vehicle_document.dart';

class DocumentsSection extends StatelessWidget {
  const DocumentsSection({
    super.key,
    required this.documents,
    required this.today,
  });

  /// Urut dari yang paling cepat habis.
  final List<VehicleDocument> documents;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    if (documents.isEmpty) {
      return const StatusCard(
        title: 'Belum ada dokumen',
        message: 'STNK, pajak, dan asuransi mobil akan tampil di sini.',
      );
    }
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Dokumen mobil',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Semantics(
          header: true,
          child: Text(
            _summary(documents.first),
            style: theme.textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            children: [
              for (final (index, document) in documents.indexed) ...[
                if (index > 0)
                  Divider(height: 1, color: theme.colorScheme.outline),
                _DocumentRow(document: document, today: today),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _summary(VehicleDocument mostUrgent) {
    final days = mostUrgent.daysLeft(today);
    return switch (mostUrgent.statusOn(today)) {
      DocumentStatus.expired => '${mostUrgent.name} sudah habis',
      DocumentStatus.expiringSoon when days == 0 =>
        '${mostUrgent.name} habis hari ini',
      DocumentStatus.expiringSoon => '${mostUrgent.name} habis $days hari lagi',
      DocumentStatus.valid => 'Semua dokumen masih berlaku',
    };
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({required this.document, required this.today});

  final VehicleDocument document;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = document.statusOn(today);
    final date = MaterialLocalizations.of(context)
        .formatShortDate(document.expiresOn);
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(document.name, style: theme.textTheme.titleMedium),
                  Text(document.number, style: secondary),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      if (status != DocumentStatus.valid) ...[
                        Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: colors.error,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                      ],
                      Expanded(
                        child: Text(
                          status == DocumentStatus.expired
                              ? 'Habis sejak $date'
                              : 'Berlaku sampai $date',
                          style: status == DocumentStatus.valid
                              ? secondary
                              : theme.textTheme.labelLarge?.copyWith(
                                  color: colors.error,
                                ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          CopyButton(label: 'Nomor ${document.name}', value: document.number),
        ],
      ),
    );
  }
}
