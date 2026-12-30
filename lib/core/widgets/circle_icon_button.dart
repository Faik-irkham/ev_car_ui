import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// Dibacakan VoiceOver, karena tombol ini tidak punya teks.
  final String label;

  /// `null` membuat tombol nonaktif.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppSizes.minTapTarget),
        backgroundColor: colors.surfaceContainerHigh,
        foregroundColor: colors.onSurface,
        disabledBackgroundColor: colors.surfaceContainer,
      ),
    );
  }
}
