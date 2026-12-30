import 'package:material_ui/material_ui.dart';

/// Satu ruas marka jalan, motif visual Kelana.
class LaneMark extends StatelessWidget {
  const LaneMark({super.key, this.width = 20});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 4,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
