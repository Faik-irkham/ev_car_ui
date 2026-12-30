import 'package:intl/intl.dart';

final _decimal = NumberFormat('#,##0.#', 'id');

/// Paling banyak satu angka desimal, dengan koma: `10,2`.
String formatNumber(num value) => _decimal.format(value);
