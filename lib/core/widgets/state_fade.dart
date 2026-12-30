import 'package:material_ui/material_ui.dart';

import '../theme/app_dimens.dart';

/// Memudarkan [child] lama ke yang baru saat [stateKey] berubah. Perubahan
/// lain pada [child] tampil langsung tanpa animasi.
class StateFade extends StatelessWidget {
  const StateFade({super.key, required this.stateKey, required this.child});

  final Object stateKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyedChild = KeyedSubtree(key: ValueKey(stateKey), child: child);
    if (MediaQuery.disableAnimationsOf(context)) return keyedChild;

    return AnimatedSwitcher(
      duration: AppMotion.stateChange,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [
          // Isi yang sedang menghilang tidak boleh ikut tertekan atau dibaca.
          for (final child in previous)
            IgnorePointer(
              key: child.key,
              child: ExcludeSemantics(child: child),
            ),
          ?current,
        ],
      ),
      child: keyedChild,
    );
  }
}
