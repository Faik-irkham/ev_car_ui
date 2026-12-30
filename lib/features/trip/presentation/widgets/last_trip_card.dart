import 'package:material_ui/material_ui.dart';

import '../../../../core/format/number_text.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/adaptive_pair.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/trip.dart';
import 'route_map.dart';

class LastTripCard extends StatelessWidget {
  const LastTripCard({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final startedAt = trip.startedAt.toLocal();
    final material = MaterialLocalizations.of(context);
    final date = material.formatShortMonthDay(startedAt);
    final time = material.formatTimeOfDay(
      TimeOfDay.fromDateTime(startedAt),
      alwaysUse24HourFormat: true,
    );

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RouteMap(
            route: trip.route,
            label:
                'Sketsa rute dari ${trip.originName} ke '
                '${trip.destinationName}',
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${trip.originName} ke ${trip.destinationName}',
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  'Perjalanan terakhir, $date pukul $time',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AdaptivePair(
                  first: _Stat('Jarak', '${formatNumber(trip.distanceKm)} km'),
                  second: _Stat('Durasi', _formatDuration(trip.duration)),
                ),
                const SizedBox(height: AppSpacing.md),
                AdaptivePair(
                  first: _Stat('Konsumsi', '${trip.consumptionWhPerKm} Wh/km'),
                  second: _Stat(
                    'Baterai terpakai',
                    '${trip.batteryUsedPercent}%',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return hours == 0 ? '$minutes menit' : '$hours jam $minutes menit';
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
