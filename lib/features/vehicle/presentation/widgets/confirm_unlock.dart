import 'package:material_ui/material_ui.dart';

Future<bool> confirmUnlock(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Buka kunci mobil?'),
      content: const Text('Siapa pun di dekat mobil bisa membuka pintunya.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Buka kunci'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
