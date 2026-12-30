import 'package:material_ui/material_ui.dart';

import '../../../../core/format/number_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/status_card.dart';
import '../../domain/entities/service_record.dart';

class ServiceHistorySection extends StatelessWidget {
  const ServiceHistorySection({super.key, required this.records});

  /// Urut dari servis terbaru.
  final List<ServiceRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) {
      return const StatusCard(
        title: 'Belum ada servis',
        message: 'Catatan bengkel muncul setelah servis pertama selesai.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Riwayat servis',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final (index, record) in records.indexed)
          _TimelineEntry(record: record, isLast: index == records.length - 1),
      ],
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({required this.record, required this.isLast});

  final ServiceRecord record;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final secondary = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return CustomPaint(
      painter: _LanePainter(
        nodeColor: colors.onSurface,
        laneColor: colors.outline,
        isLast: isLast,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.xl,
          bottom: isLast ? 0 : AppSpacing.lg,
        ),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(record.description, style: theme.textTheme.labelLarge),
              Text(
                MaterialLocalizations.of(context).formatShortDate(record.date),
                style: secondary,
              ),
              Text(
                '${record.workshopName}, ${formatNumber(record.odometerKm)} km',
                style: secondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marka jalan putus-putus yang menghubungkan satu servis ke servis
/// sebelumnya.
class _LanePainter extends CustomPainter {
  const _LanePainter({
    required this.nodeColor,
    required this.laneColor,
    required this.isLast,
  });

  static const _center = Offset(12, 10);
  static const _dash = 8.0;
  static const _gap = 6.0;

  final Color nodeColor;
  final Color laneColor;
  final bool isLast;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(_center, 6, Paint()..color = nodeColor);
    if (isLast) return;
    final lane = Paint()
      ..color = laneColor
      ..strokeWidth = 3;
    for (var y = _center.dy + 12; y + _dash <= size.height; y += _dash + _gap) {
      canvas.drawLine(
        Offset(_center.dx, y),
        Offset(_center.dx, y + _dash),
        lane,
      );
    }
  }

  @override
  bool shouldRepaint(_LanePainter old) =>
      old.nodeColor != nodeColor ||
      old.laneColor != laneColor ||
      old.isLast != isLast;
}
