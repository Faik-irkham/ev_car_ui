import 'package:material_ui/material_ui.dart';

/// Teks diperbesar pengguna sampai isi berdampingan tidak lagi muat.
bool usesLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(1) > 1.3;
