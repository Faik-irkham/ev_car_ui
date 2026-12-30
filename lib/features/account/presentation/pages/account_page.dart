import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/load/load_state_builder.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/surface_card.dart';
import '../../../settings/presentation/widgets/settings_section.dart';
import '../../domain/entities/user_profile.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/profile_header.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      onRefresh: context.read<ProfileCubit>().load,
      children: [
        LoadStateBuilder<ProfileCubit, UserProfile>(
          title: 'Profil',
          loadingMessage: 'Mengambil nama dan email akun.',
          builder: (context, profile) => ProfileHeader(profile: profile),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SettingsSection(),
        const SizedBox(height: AppSpacing.md),
        const _LicensesRow(),
      ],
    );
  }
}

class _LicensesRow extends StatelessWidget {
  const _LicensesRow();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      child: SurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => showLicensePage(
          context: context,
          applicationName: 'Kelana',
          useRootNavigator: true,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Lisensi perangkat lunak',
                style: theme.textTheme.labelLarge,
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
