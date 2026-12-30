import 'dart:math' as math;

/// Mobil melaju dari kejauhan lalu berhenti di panggung, sekali saat aplikasi
/// dibuka.
class CarArrival {
  /// Baru akan tiba.
  CarArrival() : _time = 0;

  /// Sudah parkir sejak awal.
  CarArrival.parked() : _time = seconds;

  static const seconds = 2.6;
  static const _distance = 17.0;
  static const _wheelRadius = 0.38;

  double _time;

  bool get isMoving => _time < seconds;

  double get _remaining => math.pow(1 - _time / seconds, 3).toDouble();

  /// Letak mobil di sepanjang jalan, nol di titik parkirnya.
  double get offset => -_distance * _remaining;

  /// Putaran roda dalam radian, sesuai jarak yang ditempuh.
  double get wheelTurn => offset / _wheelRadius;

  /// Belokan roda depan, 0 lurus sampai 1 terbelok penuh setelah parkir.
  double get steering {
    final t = ((_time / seconds - 0.6) / 0.4).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  void tick(double delta) => _time = math.min(_time + delta, seconds);

  void finish() => _time = seconds;
}
