import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_switch.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../domain/entities/app_settings.dart';
import '../cubit/settings_cubit.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final theme = Theme.of(context);
    return BlocBuilder<SettingsCubit, AppSettings>(
      builder: (context, settings) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Semantics(
            header: true,
            child: Text('Pengaturan', style: theme.textTheme.titleMedium),
          ),
          SurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: MergeSemantics(
              child: Row(
                children: [
                  const Expanded(
                    child: _SettingText(
                      title: 'Konfirmasi buka kunci',
                      description: 'Tanya dulu sebelum kunci mobil dibuka.',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  AppSwitch(
                    value: settings.confirmUnlock,
                    onChanged: cubit.setConfirmUnlock,
                  ),
                ],
              ),
            ),
          ),
          SurfaceCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                const _SettingText(
                  title: 'Satuan tekanan ban',
                  description: 'Dipakai di tab Mobil.',
                ),
                SegmentedButton<PressureUnit>(
                  showSelectedIcon: false,
                  segments: [
                    for (final unit in PressureUnit.values)
                      ButtonSegment(value: unit, label: Text(unit.name)),
                  ],
                  selected: {settings.pressureUnit},
                  onSelectionChanged: (selection) =>
                      cubit.setPressureUnit(selection.single),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingText extends StatelessWidget {
  const _SettingText({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.labelLarge),
        Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
