import 'package:material_ui/material_ui.dart';

class AppSwitch extends StatelessWidget {
  const AppSwitch({super.key, required this.value, required this.onChanged});

  final bool value;

  /// `null` membuat sakelar nonaktif.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: colors.primary,
      activeThumbColor: colors.onPrimary,
      inactiveTrackColor: colors.outline,
    );
  }
}
