import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'circle_icon_button.dart';

class CopyButton extends StatelessWidget {
  const CopyButton({super.key, required this.label, required this.value});

  /// Nama nilai yang disalin, misalnya "Nomor pelat".
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: Icons.copy_rounded,
      label: 'Salin ${label[0].toLowerCase()}${label.substring(1)}',
      onPressed: () => _copy(context),
    );
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: value));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label disalin.')));
  }
}
